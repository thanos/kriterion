defmodule Kriterion.Analysis.AnalysisRun do
  @moduledoc """
  Schema for tracking AI analysis runs and their results.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Kriterion.Assignments.Assignment
  alias Kriterion.Candidates.Candidate

  @type t :: %__MODULE__{}

  schema "analysis_runs" do
    belongs_to :assignment, Assignment
    belongs_to :candidate, Candidate
    field :run_type, :string
    field :provider, :string
    field :model, :string
    field :prompt_version, :string
    field :input_snapshot_hash, :string
    field :status, :string, default: "pending"
    field :raw_output, :string
    field :error_message, :string
    field :started_at, :utc_datetime
    field :completed_at, :utc_datetime

    timestamps()
  end

  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(run, attrs) do
    run
    |> cast(attrs, [
      :assignment_id, :candidate_id, :run_type, :provider, :model,
      :prompt_version, :input_snapshot_hash, :status, :raw_output,
      :error_message, :started_at, :completed_at
    ])
    |> validate_required([:assignment_id, :run_type, :provider, :model, :status])
    |> validate_inclusion(:status, ["pending", "running", "completed", "failed"])
    |> validate_inclusion(:run_type, ["candidate_assessment", "comparative", "summary"])
    |> foreign_key_constraint(:assignment_id)
    |> foreign_key_constraint(:candidate_id)
  end
end
