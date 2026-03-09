defmodule Kriterion.Artifacts.ArtifactExtraction do
  @moduledoc """
  Schema for storing extracted text and metadata from artifacts.

  Contains the raw extracted text, structured data, and quality metrics
  for each processed artifact.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Kriterion.Artifacts.Artifact

  @type t :: %__MODULE__{
          id: integer() | nil,
          artifact_id: integer() | nil,
          artifact: Artifact.t() | Ecto.Association.NotLoaded.t(),
          extracted_text: String.t() | nil,
          extracted_structure: map() | nil,
          extraction_method: String.t() | nil,
          language: String.t() | nil,
          quality_flags: map() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "artifact_extractions" do
    belongs_to :artifact, Artifact
    field :extracted_text, :string
    field :extracted_structure, :map
    field :extraction_method, :string
    field :language, :string
    field :quality_flags, :map

    timestamps()
  end

  @doc """
  Creates a changeset for artifact extraction.
  """
  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(extraction, attrs) do
    extraction
    |> cast(attrs, [
      :artifact_id,
      :extracted_text,
      :extracted_structure,
      :extraction_method,
      :language,
      :quality_flags
    ])
    |> validate_required([:artifact_id, :extracted_text, :extraction_method])
    |> foreign_key_constraint(:artifact_id)
    |> unique_constraint(:artifact_id)
  end
end
