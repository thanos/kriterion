defmodule Kriterion.Workers.ArtifactExtractWorker do
  @moduledoc """
  Oban worker for extracting text content from uploaded artifacts.

  Supports extraction from TXT, MD, and PDF files (with basic text extraction).
  """
  use Oban.Worker,
    queue: :extraction,
    max_attempts: 3

  alias Kriterion.Artifacts
  alias Kriterion.Artifacts.{Artifact, ArtifactExtraction}
  alias Kriterion.Repo

  @doc """
  Performs the extraction job for a given artifact ID.
  """
  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"artifact_id" => artifact_id}}) do
    artifact = Artifacts.get_artifact!(artifact_id)

    case extract_content(artifact) do
      {:ok, extracted_data} ->
        create_extraction(artifact, extracted_data)
        update_artifact_status(artifact, "completed")
        :ok

      {:error, reason} ->
        update_artifact_status(artifact, "failed")
        {:error, reason}
    end
  end

  defp extract_content(artifact) do
    with {:ok, content} <- Artifacts.read_artifact_content(artifact),
         {:ok, text} <- extract_text(content, artifact.mime_type) do
      {:ok, %{
        text: text,
        method: extraction_method(artifact.mime_type),
        quality: assess_quality(text)
      }}
    end
  end

  defp extract_text(content, mime_type) when mime_type in ["text/plain", "text/markdown"] do
    {:ok, content}
  end

  defp extract_text(content, "application/pdf") do
    extract_pdf_text(content)
  end

  defp extract_text(_content, _mime_type) do
    {:error, :unsupported_format}
  end

  defp extract_pdf_text(content) do
    case String.valid?(content) do
      true ->
        text = content
               |> String.replace(~r/[\x00-\x1F\x7F-\x9F]/, " ")
               |> String.trim()

        {:ok, text}

      false ->
        {:ok, "[Binary PDF content - text extraction requires additional libraries]"}
    end
  end

  defp extraction_method("text/plain"), do: "text_passthrough"
  defp extraction_method("text/markdown"), do: "markdown_passthrough"
  defp extraction_method("application/pdf"), do: "pdf_basic"
  defp extraction_method(_), do: "unknown"

  defp assess_quality(text) do
    %{
      length: String.length(text),
      has_content: String.length(String.trim(text)) > 0,
      estimated_words: length(String.split(text))
    }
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
end
