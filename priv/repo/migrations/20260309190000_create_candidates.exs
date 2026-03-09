defmodule Kriterion.Repo.Migrations.CreateCandidates do
  use Ecto.Migration

  def change do
    create table(:candidates) do
      add :assignment_id, references(:assignments, on_delete: :delete_all), null: false
      add :display_name, :string, null: false
      add :external_reference, :string
      add :status, :string, default: "pending"
      add :notes, :text

      timestamps()
    end

    create index(:candidates, [:assignment_id])
    create index(:candidates, [:status])
    create index(:candidates, [:display_name])

    create table(:candidate_artifacts) do
      add :candidate_id, references(:candidates, on_delete: :delete_all), null: false
      add :artifact_id, references(:artifacts, on_delete: :restrict), null: false
      add :artifact_role, :string, default: "resume"

      timestamps()
    end

    create index(:candidate_artifacts, [:candidate_id])
    create index(:candidate_artifacts, [:artifact_id])
    create unique_index(:candidate_artifacts, [:candidate_id, :artifact_id])
  end
end
