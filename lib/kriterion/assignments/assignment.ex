defmodule Kriterion.Assignments.Assignment do
  @moduledoc """
  Schema for assignments - evaluation workspaces containing spec, context, and candidates.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Kriterion.Accounts.User

  schema "assignments" do
    field :title, :string
    field :domain_type, :string, default: "recruitment"
    field :description, :string
    field :status, :string, default: "draft"
    field :ranking_strategy_version, :string
    field :notes, :string
    field :closed_at, :utc_datetime
    
    belongs_to :cloned_from_assignment, __MODULE__
    belongs_to :user, User

    timestamps()
  end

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
      :cloned_from_assignment_id,
      :user_id
    ])
    |> validate_required([:title, :status, :user_id])
    |> validate_inclusion(:status, ["draft", "active", "closed"])
    |> validate_inclusion(:domain_type, ["recruitment", "procurement", "generic"])
    |> validate_length(:title, min: 1, max: 255)
    |> foreign_key_constraint(:user_id)
  end

  def create_changeset(attrs) do
    %__MODULE__{}
    |> changeset(attrs)
  end
end
