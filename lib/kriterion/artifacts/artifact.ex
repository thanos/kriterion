defmodule Kriterion.Artifacts.Artifact do
  @moduledoc """
  Schema for artifacts - files uploaded for evaluation (specs, resumes, context docs).

  Artifacts are encrypted at rest and contain metadata for extraction and analysis.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @type t :: %__MODULE__{
          id: integer() | nil,
          storage_key: String.t() | nil,
          original_filename: String.t() | nil,
          mime_type: String.t() | nil,
          file_size: integer() | nil,
          checksum: String.t() | nil,
          encryption_metadata: map() | nil,
          extraction_status: String.t(),
          artifact_kind: String.t() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "artifacts" do
    field :storage_key, :string
    field :original_filename, :string
    field :mime_type, :string
    field :file_size, :integer
    field :checksum, :string
    field :encryption_metadata, :map
    field :extraction_status, :string, default: "pending"
    field :artifact_kind, :string

    timestamps()
  end

  @doc """
  Creates a changeset for artifact creation.
  """
  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(artifact, attrs) do
    artifact
    |> cast(attrs, [
      :storage_key,
      :original_filename,
      :mime_type,
      :file_size,
      :checksum,
      :encryption_metadata,
      :extraction_status,
      :artifact_kind
    ])
    |> validate_required([
      :storage_key,
      :original_filename,
      :mime_type,
      :file_size,
      :checksum
    ])
    |> validate_inclusion(:extraction_status, ["pending", "processing", "completed", "failed"])
    |> validate_number(:file_size, greater_than: 0)
    |> unique_constraint(:checksum)
  end
end
