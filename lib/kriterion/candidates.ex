defmodule Kriterion.Candidates do
  @moduledoc """
  The Candidates context handles candidate management within assignments.

  Provides functions for creating, updating, and querying candidates
  and their associated artifacts.
  """

  import Ecto.Query, warn: false
  alias Kriterion.Repo
  alias Kriterion.Candidates.Candidate

  @doc """
  Returns the list of candidates for an assignment.

  ## Examples

      iex> list_candidates(assignment_id)
      [%Candidate{}, ...]

  """
  @spec list_candidates(integer()) :: [Candidate.t()]
  def list_candidates(assignment_id) do
    from(c in Candidate,
      where: c.assignment_id == ^assignment_id,
      order_by: [desc: c.updated_at]
    )
    |> Repo.all()
  end

  @doc """
  Returns the list of candidates filtered by status.

  ## Examples

      iex> list_candidates_by_status(assignment_id, "analyzed")
      [%Candidate{status: "analyzed"}, ...]

  """
  @spec list_candidates_by_status(integer(), String.t()) :: [Candidate.t()]
  def list_candidates_by_status(assignment_id, status) do
    from(c in Candidate,
      where: c.assignment_id == ^assignment_id and c.status == ^status,
      order_by: [desc: c.updated_at]
    )
    |> Repo.all()
  end

  @doc """
  Gets a single candidate.

  Raises `Ecto.NoResultsError` if the Candidate does not exist.

  ## Examples

      iex> get_candidate!(123)
      %Candidate{}

  """
  @spec get_candidate!(integer()) :: Candidate.t()
  def get_candidate!(id), do: Repo.get!(Candidate, id)

  @doc """
  Gets a candidate with preloaded assignment.

  ## Examples

      iex> get_candidate_with_assignment!(123)
      %Candidate{assignment: %Assignment{}}

  """
  @spec get_candidate_with_assignment!(integer()) :: Candidate.t()
  def get_candidate_with_assignment!(id) do
    Candidate
    |> Repo.get!(id)
    |> Repo.preload(:assignment)
  end

  @doc """
  Creates a candidate.

  ## Examples

      iex> create_candidate(%{display_name: "John Doe", assignment_id: 1})
      {:ok, %Candidate{}}

  """
  @spec create_candidate(map()) :: {:ok, Candidate.t()} | {:error, Ecto.Changeset.t()}
  def create_candidate(attrs \\ %{}) do
    %Candidate{}
    |> Candidate.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a candidate.

  ## Examples

      iex> update_candidate(candidate, %{display_name: "Jane Doe"})
      {:ok, %Candidate{}}

  """
  @spec update_candidate(Candidate.t(), map()) ::
          {:ok, Candidate.t()} | {:error, Ecto.Changeset.t()}
  def update_candidate(%Candidate{} = candidate, attrs) do
    candidate
    |> Candidate.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a candidate.

  ## Examples

      iex> delete_candidate(candidate)
      {:ok, %Candidate{}}

  """
  @spec delete_candidate(Candidate.t()) :: {:ok, Candidate.t()} | {:error, Ecto.Changeset.t()}
  def delete_candidate(%Candidate{} = candidate) do
    Repo.delete(candidate)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking candidate changes.

  ## Examples

      iex> change_candidate(candidate)
      %Ecto.Changeset{data: %Candidate{}}

  """
  @spec change_candidate(Candidate.t(), map()) :: Ecto.Changeset.t()
  def change_candidate(%Candidate{} = candidate, attrs \\ %{}) do
    Candidate.changeset(candidate, attrs)
  end

  @doc """
  Counts candidates for an assignment.

  ## Examples

      iex> count_candidates(assignment_id)
      5

  """
  @spec count_candidates(integer()) :: integer()
  def count_candidates(assignment_id) do
    from(c in Candidate, where: c.assignment_id == ^assignment_id, select: count(c.id))
    |> Repo.one()
  end

  @doc """
  Links an artifact to a candidate.
  """
  def add_artifact_to_candidate(candidate_id, artifact_id, artifact_role \\ "resume") do
    alias Kriterion.Candidates.CandidateArtifact
    
    %CandidateArtifact{}
    |> CandidateArtifact.changeset(%{
      candidate_id: candidate_id,
      artifact_id: artifact_id,
      artifact_role: artifact_role
    })
    |> Repo.insert()
  end

  @doc """
  Gets all artifacts for a candidate.
  """
  def list_candidate_artifacts(candidate_id) do
    alias Kriterion.Candidates.CandidateArtifact
    
    from(ca in CandidateArtifact,
      where: ca.candidate_id == ^candidate_id,
      preload: [:artifact],
      order_by: [desc: ca.inserted_at]
    )
    |> Repo.all()
  end

  @doc """
  Gets artifacts of a specific role for a candidate.
  """
  def list_candidate_artifacts_by_role(candidate_id, artifact_role) do
    alias Kriterion.Candidates.CandidateArtifact
    
    from(ca in CandidateArtifact,
      where: ca.candidate_id == ^candidate_id and ca.artifact_role == ^artifact_role,
      preload: [:artifact],
      order_by: [desc: ca.inserted_at]
    )
    |> Repo.all()
  end

  @doc """
  Deletes an artifact link from a candidate.
  """
  def remove_artifact_from_candidate(candidate_id, artifact_id) do
    alias Kriterion.Candidates.CandidateArtifact
    
    from(ca in CandidateArtifact,
      where: ca.candidate_id == ^candidate_id and ca.artifact_id == ^artifact_id
    )
    |> Repo.one()
    |> case do
      nil -> {:error, :not_found}
      candidate_artifact -> Repo.delete(candidate_artifact)
    end
  end
end
