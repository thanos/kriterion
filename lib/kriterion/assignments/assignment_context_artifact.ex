defmodule Kriterion.Assignments.AssignmentContextArtifact do
  @moduledoc """
  Schema for linking assignments to their context artifacts.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Kriterion.Assignments.Assignment
  alias Kriterion.Artifacts.Artifact

  schema "assignment_context_artifacts" do
    belongs_to :assignment, Assignment
    belongs_to :artifact, Artifact
    field :category, :string
    field :version, :integer, default: 1
    field :active, :boolean, default: true

    timestamps(updated_at: false)
  end

  def changeset(context_artifact, attrs) do
    context_artifact
    |> cast(attrs, [:assignment_id, :artifact_id, :category, :version, :active])
    |> validate_required([:assignment_id, :artifact_id])
    |> foreign_key_constraint(:assignment_id)
    |> foreign_key_constraint(:artifact_id)
  end
end
