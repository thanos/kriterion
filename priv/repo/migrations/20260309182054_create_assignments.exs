defmodule Kriterion.Repo.Migrations.CreateAssignments do
  use Ecto.Migration

  def change do
    create table(:assignments) do
      add :title, :string, null: false
      add :domain_type, :string, default: "recruitment"
      add :description, :text
      add :status, :string, null: false, default: "draft"
      add :cloned_from_assignment_id, references(:assignments, on_delete: :nilify_all)
      add :ranking_strategy_version, :string
      add :notes, :text
      add :closed_at, :utc_datetime

      timestamps()
    end

    create index(:assignments, [:status])
    create index(:assignments, [:cloned_from_assignment_id])
  end
end
