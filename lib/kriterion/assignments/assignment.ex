defmodule Kriterion.Assignments.Assignment do
  @moduledoc """
  Schema for assignments - evaluation workspaces containing spec, context, and candidates.

  An assignment represents a reusable evaluation workspace with a specification,
  stable context, and a stream of incoming candidate artifacts to be analyzed.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @type t :: %__MODULE__{
          id: integer() | nil,
          title: String.t() | nil,
          domain_type: String.t(),
          description: String.t() | nil,
          status: String.t(),
          ranking_strategy_version: String.t() | nil,
          notes: String.t() | nil,
          closed_at: DateTime.t() | nil,
          cloned_from_assignment_id: integer() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "assignments" do
    field :title, :string
    field :domain_type, :string, default: "recruitment"
    field :description, :string
    field :status, :string, default: "draft"
    field :ranking_strategy_version, :string
    field :notes, :string
    field :closed_at, :utc_datetime
    
    belongs_to :cloned_from_assignment, __MODULE__

    timestamps()
  end

  @doc """
  Creates a changeset for assignment creation.
  """
  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(assignment, attrs) do
    assignment
    |> cast(attrs, [
      :title,
      :domain_type,
      :description,
      :status,
      :ranking_strategy_version,
      :notes,
      :closed_at,
      :cloned_from_assignment_id
    ])
    |> validate_required([:title, :status])
    |> validate_inclusion(:status, ["draft", "active", "closed"])
    |> validate_inclusion(:domain_type, ["recruitment", "procurement", "generic"])
    |> validate_length(:title, min: 1, max: 255)
  end

  @doc """
  Creates a changeset for creating a new assignment.
  """
  @spec create_changeset(map()) :: Ecto.Changeset.t()
  def create_changeset(attrs) do
    %__MODULE__{}
    |> changeset(attrs)
  end
end
