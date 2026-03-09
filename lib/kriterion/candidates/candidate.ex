defmodule Kriterion.Candidates.Candidate do
  @moduledoc """
  Schema for candidates - individuals or entities being evaluated within an assignment.

  Candidates have artifacts (resumes, portfolios) and can be analyzed and ranked.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Kriterion.Assignments.Assignment

  @type t :: %__MODULE__{
          id: integer() | nil,
          assignment_id: integer() | nil,
          assignment: Assignment.t() | Ecto.Association.NotLoaded.t(),
          display_name: String.t() | nil,
          external_reference: String.t() | nil,
          status: String.t(),
          notes: String.t() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "candidates" do
    belongs_to :assignment, Assignment
    field :display_name, :string
    field :external_reference, :string
    field :status, :string, default: "pending"
    field :notes, :string

    timestamps()
  end

  @doc """
  Creates a changeset for candidate creation and updates.
  """
  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(candidate, attrs) do
    candidate
    |> cast(attrs, [:assignment_id, :display_name, :external_reference, :status, :notes])
    |> validate_required([:display_name])
    |> validate_inclusion(:status, ["pending", "analyzing", "analyzed", "rejected"])
    |> validate_length(:display_name, min: 1, max: 255)
    |> foreign_key_constraint(:assignment_id)
  end
end
