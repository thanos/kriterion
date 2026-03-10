defmodule Kriterion.Workers.ArtifactExtractWorker do
  @moduledoc """
  Oban worker for extracting text content from uploaded artifacts.

  Supports extraction from TXT, MD, PDF, and DOCX files.
  Publishes real-time status updates via Phoenix.PubSub.
  """
  use Oban.Worker,
    queue: :extraction,
    max_attempts: 3

  require Logger

  alias Kriterion.Artifacts
  alias Kriterion.Artifacts.{Artifact, ArtifactExtraction}
  alias Kriterion.Repo

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"artifact_id" => artifact_id}}) do
    artifact = Artifacts.get_artifact!(artifact_id)

    broadcast_status(artifact, "processing")
    update_artifact_status(artifact, "processing")

    case extract_content(artifact) do
      {:ok, extracted_data} ->
        create_extraction(artifact, extracted_data)
        update_artifact_status(artifact, "completed")
        broadcast_status(artifact, "completed", extracted_data)
        :ok

      {:error, reason} ->
        Logger.error("Extraction failed for artifact #{artifact_id}: #{inspect(reason)}")
        update_artifact_status(artifact, "failed")
        broadcast_status(artifact, "failed", %{error: reason})
        {:error, reason}
    end
  end

  defp extract_content(artifact) do
    with {:ok, content} <- Artifacts.read_artifact_content(artifact),
         {:ok, text} <- extract_text(content, artifact.mime_type, artifact.filename) do
      {:ok, %{
        text: text,
        method: extraction_method(artifact.mime_type),
        quality: assess_quality(text)
      }}
    else
      {:error, reason} -> {:error, reason}
      error -> {:error, error}
    end
  end

  defp extract_text(content, mime_type, _filename) when mime_type in ["text/plain", "text/markdown"] do
    {:ok, content}
  end

  defp extract_text(content, "application/pdf", _filename) do
    extract_pdf_text(content)
  end

  defp extract_text(content, mime_type, filename)
       when mime_type in [
              "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
              "application/msword"
            ] do
    extract_docx_text(content, filename)
  end

  defp extract_text(_content, mime_type, _filename) do
    Logger.warning("Unsupported mime type: #{mime_type}")
    {:error, :unsupported_format}
  end

  defp extract_pdf_text(content) do
    tmp_path = Path.join(System.tmp_dir!(), "pdf_#{System.unique_integer()}.pdf")

    try do
      File.write!(tmp_path, content)
      
      case extract_pdf_via_pdftotext(tmp_path) do
        {:ok, text} -> {:ok, text}
        {:error, _reason} -> extract_pdf_text_fallback(content)
      end
    after
      File.rm(tmp_path)
    end
  rescue
    _ ->
      extract_pdf_text_fallback(content)
  end

  defp extract_pdf_via_pdftotext(path) do
    case System.cmd("pdftotext", [path, "-"], stderr_to_stdout: true) do
      {text, 0} ->
        {:ok, String.trim(text)}

      {_error, _code} ->
        {:error, :pdftotext_not_available}
    end
  rescue
    _ -> {:error, :pdftotext_failed}
  end

  defp extract_pdf_text_fallback(content) do
    case String.valid?(content) do
      true ->
        text = content
               |> String.replace(~r/[\x00-\x1F\x7F-\x9F]/, " ")
               |> String.trim()

        {:ok, text}

      false ->
        {:ok, "[Binary PDF content - extraction failed. Please upload as text or DOCX.]"}
    end
  end

  defp extract_docx_text(content, filename) do
    tmp_path = Path.join(System.tmp_dir!(), "docx_#{System.unique_integer()}_#{filename}")

    try do
      File.write!(tmp_path, content)
      
      case extract_docx_via_unzip(tmp_path) do
        {:ok, text} -> {:ok, text}
        {:error, reason} -> {:error, reason}
      end
    after
      File.rm(tmp_path)
    end
  end

  defp extract_docx_via_unzip(path) do
    case System.cmd("unzip", ["-p", path, "word/document.xml"], stderr_to_stdout: true) do
      {xml_content, 0} ->
        text = extract_text_from_xml(xml_content)
        {:ok, text}

      {error, _code} ->
        Logger.error("DOCX unzip failed: #{error}")
        {:error, :docx_extraction_failed}
    end
  rescue
    error ->
      Logger.error("DOCX extraction error: #{inspect(error)}")
      {:error, :docx_extraction_failed}
  end

  defp extract_text_from_xml(xml_content) do
    xml_content
    |> String.replace(~r/<w:t[^>]*>/, "")
    |> String.replace(~r/<\/w:t>/, " ")
    |> String.replace(~r/<[^>]+>/, "")
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  defp extraction_method("text/plain"), do: "text_passthrough"
  defp extraction_method("text/markdown"), do: "markdown_passthrough"
  defp extraction_method("application/pdf"), do: "pdf_pdftotext"
  defp extraction_method(mime) when mime in [
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
    "application/msword"
  ], do: "docx_unzip"
  defp extraction_method(_), do: "unknown"

  defp assess_quality(text) do
    words = String.split(text)
    word_count = length(words)
    char_count = String.length(text)
    
    %{
      length: char_count,
      has_content: String.length(String.trim(text)) > 0,
      estimated_words: word_count,
      avg_word_length: if(word_count > 0, do: char_count / word_count, else: 0),
      quality_score: calculate_quality_score(text, word_count)
    }
  end

  defp calculate_quality_score(text, word_count) do
    cond do
      String.length(text) < 10 -> 0.1
      word_count < 50 -> 0.5
      word_count < 500 -> 0.8
      true -> 1.0
    end
  end

  defp create_extraction(artifact, extracted_data) do
    %ArtifactExtraction{}
    |> ArtifactExtraction.changeset(%{
      artifact_id: artifact.id,
      extracted_text: extracted_data.text,
      extraction_method: extracted_data.method,
      language: "en",
      quality_flags: extracted_data.quality
    })
    |> Repo.insert()
  end

  defp update_artifact_status(artifact, status) do
    artifact
    |> Ecto.Changeset.change(%{extraction_status: status})
    |> Repo.update()
  end

  defp broadcast_status(artifact, status, data \\ %{}) do
    Phoenix.PubSub.broadcast(
      Kriterion.PubSub,
      "artifact:#{artifact.id}",
      {:extraction_status, %{
        artifact_id: artifact.id,
        status: status,
        data: data
      }}
    )
  end
end
