defmodule Kriterion.ArtifactsTest do
  use Kriterion.DataCase

  alias Kriterion.Artifacts
  alias Kriterion.Artifacts.Artifact

  @test_file_content "Test file content for artifact"
  @test_storage_dir "priv/secure_storage/artifacts"

  setup do
    File.mkdir_p!(@test_storage_dir)
    on_exit(fn -> File.rm_rf!(@test_storage_dir) end)
    :ok
  end

  describe "list_artifacts/0" do
    test "returns all artifacts" do
      artifact = insert_artifact()
      assert length(Artifacts.list_artifacts()) == 1
      assert hd(Artifacts.list_artifacts()).id == artifact.id
    end

    test "returns empty list when no artifacts" do
      assert Artifacts.list_artifacts() == []
    end
  end

  describe "get_artifact!/1" do
    test "returns the artifact with given id" do
      artifact = insert_artifact()
      assert Artifacts.get_artifact!(artifact.id).id == artifact.id
    end

    test "raises when artifact not found" do
      assert_raise Ecto.NoResultsError, fn ->
        Artifacts.get_artifact!(999_999)
      end
    end
  end

  describe "create_artifact/1" do
    test "creates artifact from file path" do
      temp_file = create_temp_file(@test_file_content)

      attrs = %{
        path: temp_file,
        filename: "test.txt",
        kind: "spec"
      }

      assert {:ok, %Artifact{} = artifact} = Artifacts.create_artifact(attrs)
      assert artifact.original_filename == "test.txt"
      assert artifact.artifact_kind == "spec"
      assert artifact.extraction_status == "pending"
      assert artifact.storage_key != nil
      assert artifact.checksum != nil

      File.rm(temp_file)
    end

    test "stores file in partitioned directory" do
      temp_file = create_temp_file(@test_file_content)

      attrs = %{
        path: temp_file,
        filename: "test.pdf",
        kind: "document"
      }

      assert {:ok, artifact} = Artifacts.create_artifact(attrs)
      
      stored_path = Artifacts.get_artifact_path(artifact.storage_key)
      assert File.exists?(stored_path)

      File.rm(temp_file)
    end
  end

  describe "delete_artifact/1" do
    test "deletes the artifact and its file" do
      artifact = insert_artifact()
      stored_path = Artifacts.get_artifact_path(artifact.storage_key)

      assert File.exists?(stored_path)
      assert {:ok, %Artifact{}} = Artifacts.delete_artifact(artifact)
      assert_raise Ecto.NoResultsError, fn -> Artifacts.get_artifact!(artifact.id) end
      refute File.exists?(stored_path)
    end
  end

  describe "change_artifact/2" do
    test "returns a changeset" do
      artifact = insert_artifact()
      assert %Ecto.Changeset{} = Artifacts.change_artifact(artifact)
    end
  end

  describe "read_artifact_content/1" do
    test "reads artifact content from storage" do
      temp_file = create_temp_file("Hello World")
      
      attrs = %{
        path: temp_file,
        filename: "hello.txt",
        kind: "document"
      }

      {:ok, artifact} = Artifacts.create_artifact(attrs)
      {:ok, content} = Artifacts.read_artifact_content(artifact)
      
      assert content == "Hello World"
      File.rm(temp_file)
    end
  end

  defp create_temp_file(content) do
    temp_path = Path.join([System.tmp_dir!(), "test_#{:rand.uniform(100000)}.txt"])
    File.write!(temp_path, content)
    temp_path
  end

  defp insert_artifact do
    temp_file = create_temp_file(@test_file_content)
    
    {:ok, artifact} = Artifacts.create_artifact(%{
      path: temp_file,
      filename: "test_artifact_#{System.unique_integer([:positive])}.txt",
      kind: "document"
    })

    File.rm(temp_file)
    artifact
  end
end
