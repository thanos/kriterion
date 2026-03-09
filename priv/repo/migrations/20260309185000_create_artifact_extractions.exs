defmodule Kriterion.Repo.Migrations.CreateArtifactExtractions do
  use Ecto.Migration

  def change do
    create table(:artifact_extractions) do
      add :artifact_id, references(:artifacts, on_delete: :delete_all), null: false
      add :extracted_text, :text
      add :extracted_structure, :map
      add :extraction_method, :string
      add :language, :string
      add :quality_flags, :map

      timestamps()
    end

    create unique_index(:artifact_extractions, [:artifact_id])
    create index(:artifact_extractions, [:extraction_method])
  end
end
