defmodule Kriterion.Workers.ArtifactExtractWorkerTest do
  use Kriterion.DataCase, async: true
  use Oban.Testing, repo: Kriterion.Repo

  alias Kriterion.Artifacts
  alias Kriterion.Artifacts.{Artifact, ArtifactExtraction}
  alias Kriterion.Workers.ArtifactExtractWorker
  alias Kriterion.Repo

  @test_storage_dir "priv/secure_storage/artifacts"

  setup do
    File.mkdir_p!(@test_storage_dir)
    on_exit(fn -> File.rm_rf!(@test_storage_dir) end)
    :ok
  end

  describe "perform/1" do
    test "extracts text from plain text file" do
      artifact = create_artifact("Hello World", "test.txt", "text/plain")

      assert :ok = perform_job(ArtifactExtractWorker, %{artifact_id: artifact.id})

      extraction = Repo.get_by(ArtifactExtraction, artifact_id: artifact.id)
      assert extraction != nil
      assert extraction.extracted_text == "Hello World"
      assert extraction.extraction_method == "text_passthrough"
      assert extraction.language == "en"

      updated_artifact = Artifacts.get_artifact!(artifact.id)
      assert updated_artifact.extraction_status == "completed"
    end

    test "extracts text from markdown file" do
      content = "# Title\n\nSome **bold** text"
      artifact = create_artifact(content, "test.md", "text/markdown")

      assert :ok = perform_job(ArtifactExtractWorker, %{artifact_id: artifact.id})

      extraction = Repo.get_by(ArtifactExtraction, artifact_id: artifact.id)
      assert extraction != nil
      assert extraction.extracted_text == content
      assert extraction.extraction_method == "markdown_passthrough"
    end

    test "handles PDF files with basic extraction" do
      content = "PDF content here"
      artifact = create_artifact(content, "test.pdf", "application/pdf")

      assert :ok = perform_job(ArtifactExtractWorker, %{artifact_id: artifact.id})

      extraction = Repo.get_by(ArtifactExtraction, artifact_id: artifact.id)
      assert extraction != nil
      assert extraction.extraction_method == "pdf_basic"
    end

    test "tracks quality metrics" do
      content = "This is a test document with multiple words"
      artifact = create_artifact(content, "test.txt", "text/plain")

      assert :ok = perform_job(ArtifactExtractWorker, %{artifact_id: artifact.id})

      extraction = Repo.get_by(ArtifactExtraction, artifact_id: artifact.id)
      assert extraction.quality_flags["has_content"] == true
      assert extraction.quality_flags["length"] > 0
      assert extraction.quality_flags["estimated_words"] > 0
    end

    test "marks artifact as failed on error" do
      artifact = create_artifact("test", "test.unknown", "application/unknown")

      result = perform_job(ArtifactExtractWorker, %{artifact_id: artifact.id})
      assert {:error, :unsupported_format} = result

      updated_artifact = Artifacts.get_artifact!(artifact.id)
      assert updated_artifact.extraction_status == "failed"
    end
  end

  describe "extraction enqueueing" do
    test "extracts text immediately when artifact is created in test mode" do
      temp_file = create_temp_file("Test content for extraction")

      {:ok, artifact} = Artifacts.create_artifact(%{
        path: temp_file,
        filename: "test.txt",
        kind: "spec"
      })

      extraction = Repo.get_by(ArtifactExtraction, artifact_id: artifact.id)
      assert extraction != nil
      assert extraction.extracted_text == "Test content for extraction"

      File.rm(temp_file)
    end
  end

  defp create_artifact(content, filename, mime_type) do
    temp_file = create_temp_file(content)

    {:ok, artifact} = Artifacts.create_artifact(%{
      path: temp_file,
      filename: filename,
      kind: "document"
    })

    artifact
    |> Ecto.Changeset.change(%{mime_type: mime_type})
    |> Repo.update!()

    File.rm(temp_file)

    Artifacts.get_artifact!(artifact.id)
  end

  defp create_temp_file(content) do
    temp_path = Path.join([System.tmp_dir!(), "test_#{:rand.uniform(100000)}.txt"])
    File.write!(temp_path, content)
    temp_path
  end
end
