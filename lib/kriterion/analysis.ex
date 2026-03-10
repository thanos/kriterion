defmodule Kriterion.Analysis do
  @moduledoc """
  The Analysis context handles AI-powered candidate assessment.

  Provides functions for running analyses, storing results,
  and retrieving assessments.
  """

  import Ecto.Query, warn: false
  alias Kriterion.Repo
  alias Kriterion.LLM
  alias Kriterion.Analysis.{AnalysisRun, CandidateAssessment}
  alias Kriterion.Assignments
  alias Kriterion.Candidates

  @prompt_version "1.0.0"

  @doc """
  Analyzes a candidate against an assignment's specification.
  """
  @spec analyze_candidate(integer(), integer()) :: {:ok, CandidateAssessment.t()} | {:error, term()}
  def analyze_candidate(assignment_id, candidate_id) do
    with {:ok, run} <- create_analysis_run(assignment_id, candidate_id),
         {:ok, result} <- perform_analysis(run),
         {:ok, assessment} <- create_assessment(run, result) do
      update_run_status(run, "completed")
      Candidates.update_candidate(Candidates.get_candidate!(candidate_id), %{status: "analyzed"})
      {:ok, assessment}
    else
      {:error, reason} = error ->
        if run = get_latest_run(candidate_id) do
          update_run_status(run, "failed", inspect(reason))
        end
        error
    end
  end

  @doc """
  Gets the latest assessment for a candidate.
  """
  @spec get_candidate_assessment(integer()) :: CandidateAssessment.t() | nil
  def get_candidate_assessment(candidate_id) do
    from(a in CandidateAssessment,
      where: a.candidate_id == ^candidate_id and is_nil(a.superseded_by_id),
      order_by: [desc: a.inserted_at],
      limit: 1
    )
    |> Repo.one()
  end

  @doc """
  Lists all assessments for an assignment.
  """
  @spec list_assessments(integer()) :: [CandidateAssessment.t()]
  def list_assessments(assignment_id) do
    from(a in CandidateAssessment,
      where: a.assignment_id == ^assignment_id and is_nil(a.superseded_by_id),
      preload: [:candidate],
      order_by: [desc: a.total_score]
    )
    |> Repo.all()
  end

  @doc """
  Creates an analysis run record.
  """
  @spec create_analysis_run(integer(), integer()) :: {:ok, AnalysisRun.t()} | {:error, term()}
  def create_analysis_run(assignment_id, candidate_id) do
    provider_info = LLM.get_provider_info()

    %AnalysisRun{}
    |> AnalysisRun.changeset(%{
      assignment_id: assignment_id,
      candidate_id: candidate_id,
      run_type: "candidate_assessment",
      provider: provider_info.provider,
      model: provider_info.model,
      prompt_version: @prompt_version,
      status: "running",
      started_at: DateTime.utc_now()
    })
    |> Repo.insert()
  end

  defp perform_analysis(run) do
    assignment = Assignments.get_assignment!(run.assignment_id)
    candidate = Candidates.get_candidate!(run.candidate_id)

    prompt = build_assessment_prompt(assignment, candidate)

    case LLM.chat_json([%{role: "user", content: prompt}]) do
      {:ok, result} ->
        update_run_raw_output(run, Jason.encode!(result))
        {:ok, result}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp build_assessment_prompt(assignment, candidate) do
    """
    You are an expert evaluator. Analyze this candidate for the given role.

    ## Role/Assignment
    Title: #{assignment.title}
    Description: #{assignment.description || "Not provided"}
    Domain: #{assignment.domain_type}

    ## Candidate
    Name: #{candidate.display_name}
    Reference: #{candidate.external_reference || "Not provided"}
    Notes: #{candidate.notes || "Not provided"}

    Provide your assessment as JSON with this structure:
    ```json
    {
      "summary_short": "1-2 sentence summary",
      "summary_long": "Detailed 2-3 paragraph assessment",
      "strengths": ["strength 1", "strength 2", "strength 3"],
      "concerns": ["concern 1", "concern 2"],
      "fit_analysis": "How well does this candidate fit the role?",
      "risk_flags": ["Any red flags or risks"],
      "missing_information": ["What information would help the evaluation?"],
      "scores": {
        "role_fit": 85,
        "technical_fit": 80,
        "communication": 90,
        "overall": 85
      },
      "total_score": 85,
      "confidence": 70,
      "recommendation": "yes"
    }
    ```

    The recommendation must be one of: strong_yes, yes, maybe, no, strong_no
    Scores are 0-100. Confidence is 0-100 based on available information.
    """
  end

  defp create_assessment(run, result) do
    %CandidateAssessment{}
    |> CandidateAssessment.changeset(%{
      assignment_id: run.assignment_id,
      candidate_id: run.candidate_id,
      analysis_run_id: run.id,
      summary_short: result["summary_short"],
      summary_long: result["summary_long"],
      strengths: result["strengths"] || [],
      concerns: result["concerns"] || [],
      fit_analysis: result["fit_analysis"],
      risk_flags: result["risk_flags"] || [],
      missing_information: result["missing_information"] || [],
      structured_scores: result["scores"] || %{},
      total_score: result["total_score"] || 0,
      confidence_score: result["confidence"] || 0,
      recommendation: result["recommendation"] || "maybe"
    })
    |> Repo.insert()
  end

  defp update_run_status(run, status, error_message \\ nil) do
    changes = %{
      status: status,
      completed_at: DateTime.utc_now()
    }

    changes = if error_message, do: Map.put(changes, :error_message, error_message), else: changes

    run
    |> Ecto.Changeset.change(changes)
    |> Repo.update()
  end

  defp update_run_raw_output(run, output) do
    run
    |> Ecto.Changeset.change(%{raw_output: output})
    |> Repo.update()
  end

  defp get_latest_run(candidate_id) do
    from(r in AnalysisRun,
      where: r.candidate_id == ^candidate_id,
      order_by: [desc: r.inserted_at],
      limit: 1
    )
    |> Repo.one()
  end
end
