defmodule Kriterion.Analysis.CandidateAssessment do
  @moduledoc """
  Schema for storing structured AI assessments of candidates.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias Kriterion.Assignments.Assignment
  alias Kriterion.Candidates.Candidate
  alias Kriterion.Analysis.AnalysisRun

  @type t :: %__MODULE__{}

  schema "candidate_assessments" do
    belongs_to :assignment, Assignment
    belongs_to :candidate, Candidate
    belongs_to :analysis_run, AnalysisRun
    belongs_to :superseded_by, __MODULE__
    field :summary_short, :string
    field :summary_long, :string
    field :strengths, {:array, :string}
    field :concerns, {:array, :string}
    field :fit_analysis, :string
    field :risk_flags, {:array, :string}
    field :missing_information, {:array, :string}
    field :structured_scores, :map
    field :total_score, :decimal
    field :confidence_score, :decimal
    field :recommendation, :string

    timestamps()
  end

  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(assessment, attrs) do
    assessment
    |> cast(attrs, [
      :assignment_id, :candidate_id, :analysis_run_id, :superseded_by_id,
      :summary_short, :summary_long, :strengths, :concerns, :fit_analysis,
      :risk_flags, :missing_information, :structured_scores, :total_score,
      :confidence_score, :recommendation
    ])
    |> validate_required([:assignment_id, :candidate_id, :summary_short])
    |> validate_inclusion(:recommendation, ["strong_yes", "yes", "maybe", "no", "strong_no"])
    |> foreign_key_constraint(:assignment_id)
    |> foreign_key_constraint(:candidate_id)
  end
end
