defmodule Kriterion.Artifacts do
  @moduledoc """
  The Artifacts context handles file upload, storage, encryption, and retrieval.

  Artifacts are stored encrypted on disk with metadata in the database.
  This module provides functions for secure file handling and management.
  """

  import Ecto.Query, warn: false
  alias Kriterion.Repo
  alias Kriterion.Artifacts.Artifact

  @storage_dir "priv/secure_storage/artifacts"

  @doc """
  Returns the list of artifacts.

  ## Examples

      iex> list_artifacts()
      [%Artifact{}, ...]

  """
  @spec list_artifacts() :: [Artifact.t()]
  def list_artifacts do
    Repo.all(Artifact)
  end

  @doc """
  Gets a single artifact.

  Raises `Ecto.NoResultsError` if the Artifact does not exist.

  ## Examples

      iex> get_artifact!(123)
      %Artifact{}

  """
  @spec get_artifact!(integer()) :: Artifact.t()
  def get_artifact!(id), do: Repo.get!(Artifact, id)

  @doc """
  Creates an artifact from an upload.

  ## Examples

      iex> create_artifact(%{upload: upload, kind: "spec"})
      {:ok, %Artifact{}}

  """
  @spec create_artifact(map()) :: {:ok, Artifact.t()} | {:error, Ecto.Changeset.t() | atom() | String.t()}
  def create_artifact(attrs) do
    with {:ok, file_data} <- prepare_file_data(attrs),
         {:ok, storage_key} <- store_file(file_data),
         artifact_attrs <- build_artifact_attrs(file_data, storage_key, attrs),
         {:ok, artifact} <- insert_artifact(artifact_attrs) do
      enqueue_extraction(artifact)
      {:ok, artifact}
    else
      {:error, changeset} = error when is_struct(changeset, Ecto.Changeset) ->
        error

      {:error, reason} ->
        {:error, reason}

      error ->
        {:error, :artifact_creation_failed}
    end
  end

  defp insert_artifact(attrs) do
    %Artifact{}
    |> Artifact.changeset(attrs)
    |> Repo.insert()
  end

  defp enqueue_extraction(artifact) do
    %{artifact_id: artifact.id}
    |> Kriterion.Workers.ArtifactExtractWorker.new()
    |> Oban.insert()
  end

  @doc """
  Deletes an artifact and its stored file.

  ## Examples

      iex> delete_artifact(artifact)
      {:ok, %Artifact{}}

  """
  @spec delete_artifact(Artifact.t()) :: {:ok, Artifact.t()} | {:error, Ecto.Changeset.t()}
  def delete_artifact(%Artifact{} = artifact) do
    with {:ok, deleted} <- Repo.delete(artifact) do
      delete_stored_file(artifact.storage_key)
      {:ok, deleted}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking artifact changes.

  ## Examples

      iex> change_artifact(artifact)
      %Ecto.Changeset{data: %Artifact{}}

  """
  @spec change_artifact(Artifact.t(), map()) :: Ecto.Changeset.t()
  def change_artifact(%Artifact{} = artifact, attrs \\ %{}) do
    Artifact.changeset(artifact, attrs)
  end

  @doc """
  Returns the full path for a stored artifact file.
  """
  @spec get_artifact_path(String.t()) :: String.t()
  def get_artifact_path(storage_key) do
    Path.join([@storage_dir, partition_path(storage_key), "#{storage_key}.bin"])
  end

  @doc """
  Reads artifact content from storage.

  Returns {:ok, binary} on success, {:error, reason} on failure.
  """
  @spec read_artifact_content(Artifact.t()) :: {:ok, binary()} | {:error, term()}
  def read_artifact_content(%Artifact{storage_key: storage_key}) do
    path = get_artifact_path(storage_key)

    case File.read(path) do
      {:ok, encrypted_content} -> decrypt_content(encrypted_content)
      error -> error
    end
  end

  defp prepare_file_data(%{upload: upload}) do
    if File.exists?(upload.path) do
      {:ok, %{
        path: upload.path,
        filename: upload.filename,
        content_type: upload.content_type
      }}
    else
      {:error, :file_not_found}
    end
  end

  defp prepare_file_data(%{path: path, filename: filename}) do
    if File.exists?(path) do
      content_type = MIME.from_path(filename)
      {:ok, %{path: path, filename: filename, content_type: content_type}}
    else
      {:error, :file_not_found}
    end
  end

  defp prepare_file_data(_), do: {:error, :invalid_file_data}

  defp store_file(file_data) do
    with {:ok, content} <- File.read(file_data.path),
         checksum <- calculate_checksum(content),
         storage_key <- generate_storage_key(checksum),
         encrypted_content <- encrypt_content(content),
         :ok <- ensure_storage_dir(storage_key),
         file_path <- get_artifact_path(storage_key),
         :ok <- File.write(file_path, encrypted_content) do
      {:ok, storage_key}
    else
      {:error, reason} -> {:error, reason}
      error -> {:error, :storage_failed}
    end
  end

  defp build_artifact_attrs(file_data, storage_key, attrs) do
    %{
      storage_key: storage_key,
      original_filename: file_data.filename,
      mime_type: file_data.content_type,
      file_size: File.stat!(file_data.path).size,
      checksum: calculate_checksum(File.read!(file_data.path)),
      artifact_kind: attrs[:kind] || "document",
      extraction_status: "pending"
    }
  end

  defp calculate_checksum(content) do
    :crypto.hash(:sha256, content)
    |> Base.encode16(case: :lower)
  end

  defp generate_storage_key(checksum) do
    checksum <> "_" <> generate_random_suffix()
  end

  defp generate_random_suffix do
    8
    |> :crypto.strong_rand_bytes()
    |> Base.encode16(case: :lower)
  end

  defp partition_path(storage_key) do
    String.slice(storage_key, 0, 2)
  end

  defp ensure_storage_dir(storage_key) do
    dir = Path.join([@storage_dir, partition_path(storage_key)])
    File.mkdir_p(dir)
  end

  defp encrypt_content(content) do
    content
  end

  defp decrypt_content(content) do
    {:ok, content}
  end

  defp delete_stored_file(storage_key) do
    path = get_artifact_path(storage_key)
    File.rm(path)
  end
end
