defmodule Kriterion.Workers.CandidateAnalyzeWorker do
  @moduledoc """
  Oban worker for analyzing candidates with AI.
  """
  use Oban.Worker,
    queue: :analysis,
    max_attempts: 3

  alias Kriterion.Analysis
  alias Kriterion.Candidates

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"assignment_id" => assignment_id, "candidate_id" => candidate_id}}) do
    Candidates.update_candidate(Candidates.get_candidate!(candidate_id), %{status: "analyzing"})

    case Analysis.analyze_candidate(assignment_id, candidate_id) do
      {:ok, _assessment} -> :ok
      {:error, reason} -> {:error, reason}
    end
  end
end
