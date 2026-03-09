defmodule Kriterion.Repo.Migrations.CreateArtifacts do
  use Ecto.Migration

  def change do
    create table(:artifacts) do
      add :storage_key, :string, null: false
      add :original_filename, :string, null: false
      add :mime_type, :string, null: false
      add :file_size, :bigint, null: false
      add :checksum, :string, null: false
      add :encryption_metadata, :map
      add :extraction_status, :string, default: "pending"
      add :artifact_kind, :string

      timestamps()
    end

    create unique_index(:artifacts, [:checksum])
    create index(:artifacts, [:extraction_status])
    create index(:artifacts, [:artifact_kind])

    create table(:assignment_specs) do
      add :assignment_id, references(:assignments, on_delete: :delete_all), null: false
      add :artifact_id, references(:artifacts, on_delete: :restrict), null: false
      add :version, :integer, default: 1
      add :active, :boolean, default: true

      timestamps()
    end

    create index(:assignment_specs, [:assignment_id])
    create index(:assignment_specs, [:artifact_id])
    create unique_index(:assignment_specs, [:assignment_id, :version])

    create table(:assignment_context_artifacts) do
      add :assignment_id, references(:assignments, on_delete: :delete_all), null: false
      add :artifact_id, references(:artifacts, on_delete: :restrict), null: false
      add :category, :string
      add :version, :integer, default: 1
      add :active, :boolean, default: true

      timestamps()
    end

    create index(:assignment_context_artifacts, [:assignment_id])
    create index(:assignment_context_artifacts, [:artifact_id])
    create index(:assignment_context_artifacts, [:category])
  end
end
