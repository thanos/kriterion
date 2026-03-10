defmodule Kriterion.Repo.Migrations.CreateAnalysisTables do
  use Ecto.Migration

  def change do
    create table(:analysis_runs) do
      add :assignment_id, references(:assignments, on_delete: :delete_all), null: false
      add :candidate_id, references(:candidates, on_delete: :delete_all)
      add :run_type, :string, null: false
      add :provider, :string, null: false
      add :model, :string, null: false
      add :prompt_version, :string
      add :input_snapshot_hash, :string
      add :status, :string, default: "pending", null: false
      add :raw_output, :text
      add :error_message, :text
      add :started_at, :utc_datetime
      add :completed_at, :utc_datetime

      timestamps()
    end

    create index(:analysis_runs, [:assignment_id])
    create index(:analysis_runs, [:candidate_id])
    create index(:analysis_runs, [:status])
    create index(:analysis_runs, [:run_type])

    create table(:candidate_assessments) do
      add :assignment_id, references(:assignments, on_delete: :delete_all), null: false
      add :candidate_id, references(:candidates, on_delete: :delete_all), null: false
      add :analysis_run_id, references(:analysis_runs, on_delete: :nilify_all)
      add :summary_short, :text
      add :summary_long, :text
      add :strengths, {:array, :string}
      add :concerns, {:array, :string}
      add :fit_analysis, :text
      add :risk_flags, {:array, :string}
      add :missing_information, {:array, :string}
      add :structured_scores, :map
      add :total_score, :decimal
      add :confidence_score, :decimal
      add :recommendation, :string
      add :superseded_by_id, references(:candidate_assessments, on_delete: :nilify_all)

      timestamps()
    end

    create index(:candidate_assessments, [:assignment_id])
    create index(:candidate_assessments, [:candidate_id])
    create index(:candidate_assessments, [:analysis_run_id])
    create unique_index(:candidate_assessments, [:candidate_id], 
      where: "superseded_by_id IS NULL",
      name: :active_assessment_per_candidate)
  end
end
