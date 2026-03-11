defmodule Kriterion.Candidates.CandidateArtifact do
  @moduledoc """
  Schema for linking candidates to their artifacts (resume, portfolio, etc).
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Kriterion.Candidates.Candidate
  alias Kriterion.Artifacts.Artifact

  schema "candidate_artifacts" do
    belongs_to :candidate, Candidate
    belongs_to :artifact, Artifact
    field :artifact_role, :string

    timestamps()
  end

  def changeset(candidate_artifact, attrs) do
    candidate_artifact
    |> cast(attrs, [:candidate_id, :artifact_id, :artifact_role])
    |> validate_required([:candidate_id, :artifact_id])
    |> validate_inclusion(:artifact_role, ["resume", "portfolio", "cover_letter", "other"])
    |> foreign_key_constraint(:candidate_id)
    |> foreign_key_constraint(:artifact_id)
    |> unique_constraint([:candidate_id, :artifact_id])
  end
end
