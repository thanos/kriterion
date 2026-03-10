defmodule Kriterion.Assignments.AssignmentSpec do
  @moduledoc """
  Schema for linking assignments to their specification artifacts.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Kriterion.Assignments.Assignment
  alias Kriterion.Artifacts.Artifact

  schema "assignment_specs" do
    belongs_to :assignment, Assignment
    belongs_to :artifact, Artifact
    field :version, :integer, default: 1
    field :active, :boolean, default: true

    timestamps(updated_at: false)
  end

  def changeset(assignment_spec, attrs) do
    assignment_spec
    |> cast(attrs, [:assignment_id, :artifact_id, :version, :active])
    |> validate_required([:assignment_id, :artifact_id])
    |> foreign_key_constraint(:assignment_id)
    |> foreign_key_constraint(:artifact_id)
  end
end
