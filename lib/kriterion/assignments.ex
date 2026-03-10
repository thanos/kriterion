defmodule Kriterion.Assignments do
  @moduledoc """
  The Assignments context handles creation, management, and querying of assignments.

  Assignments are evaluation workspaces that contain specifications, context artifacts,
  and candidate submissions. This context provides functions for CRUD operations,
  filtering, cloning, and status management.
  """

  import Ecto.Query, warn: false
  alias Kriterion.Repo
  alias Kriterion.Assignments.Assignment

  @doc """
  Returns the list of assignments for a specific user.

  ## Examples

      iex> list_assignments(user_id)
      [%Assignment{}, ...]

  """
  @spec list_assignments(integer()) :: [Assignment.t()]
  def list_assignments(user_id) do
    from(a in Assignment, 
      where: a.user_id == ^user_id,
      order_by: [desc: a.updated_at]
    )
    |> Repo.all()
  end

  @doc """
  Returns the list of assignments filtered by status for a specific user.

  ## Examples

      iex> list_assignments_by_status(user_id, "active")
      [%Assignment{status: "active"}, ...]

  """
  @spec list_assignments_by_status(integer(), String.t()) :: [Assignment.t()]
  def list_assignments_by_status(user_id, status) do
    from(a in Assignment, 
      where: a.user_id == ^user_id and a.status == ^status,
      order_by: [desc: a.updated_at]
    )
    |> Repo.all()
  end

  @doc """
  Gets a single assignment, ensuring it belongs to the user.

  ## Examples

      iex> get_user_assignment!(user_id, 123)
      %Assignment{}

  """
  @spec get_user_assignment!(integer(), integer()) :: Assignment.t()
  def get_user_assignment!(user_id, id) do
    from(a in Assignment, where: a.id == ^id and a.user_id == ^user_id)
    |> Repo.one!()
  end

  @doc """
  Gets a single assignment.

  Raises `Ecto.NoResultsError` if the Assignment does not exist.

  ## Examples

      iex> get_assignment!(123)
      %Assignment{}

      iex> get_assignment!(456)
      ** (Ecto.NoResultsError)

  """
  @spec get_assignment!(integer()) :: Assignment.t()
  def get_assignment!(id), do: Repo.get!(Assignment, id)

  @doc """
  Creates an assignment.

  ## Examples

      iex> create_assignment(%{title: "Senior Engineer"})
      {:ok, %Assignment{}}

      iex> create_assignment(%{title: nil})
      {:error, %Ecto.Changeset{}}

  """
  @spec create_assignment(map()) :: {:ok, Assignment.t()} | {:error, Ecto.Changeset.t()}
  def create_assignment(attrs \\ %{}) do
    %Assignment{}
    |> Assignment.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an assignment.

  ## Examples

      iex> update_assignment(assignment, %{title: "Updated Title"})
      {:ok, %Assignment{}}

      iex> update_assignment(assignment, %{title: nil})
      {:error, %Ecto.Changeset{}}

  """
  @spec update_assignment(Assignment.t(), map()) ::
          {:ok, Assignment.t()} | {:error, Ecto.Changeset.t()}
  def update_assignment(%Assignment{} = assignment, attrs) do
    assignment
    |> Assignment.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an assignment.

  ## Examples

      iex> delete_assignment(assignment)
      {:ok, %Assignment{}}

      iex> delete_assignment(assignment)
      {:error, %Ecto.Changeset{}}

  """
  @spec delete_assignment(Assignment.t()) :: {:ok, Assignment.t()} | {:error, Ecto.Changeset.t()}
  def delete_assignment(%Assignment{} = assignment) do
    Repo.delete(assignment)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking assignment changes.

  ## Examples

      iex> change_assignment(assignment)
      %Ecto.Changeset{data: %Assignment{}}

  """
  @spec change_assignment(Assignment.t(), map()) :: Ecto.Changeset.t()
  def change_assignment(%Assignment{} = assignment, attrs \\ %{}) do
    Assignment.changeset(assignment, attrs)
  end

  @doc """
  Clones an assignment with optional attribute overrides.

  ## Examples

      iex> clone_assignment(assignment, %{title: "Cloned Assignment"})
      {:ok, %Assignment{}}

  """
  @spec clone_assignment(Assignment.t(), map()) ::
          {:ok, Assignment.t()} | {:error, Ecto.Changeset.t()}
  def clone_assignment(%Assignment{} = source_assignment, attrs \\ %{}) do
    source_assignment
    |> Map.from_struct()
    |> Map.drop([:id, :inserted_at, :updated_at, :__meta__])
    |> Map.put(:cloned_from_assignment_id, source_assignment.id)
    |> Map.put(:status, "draft")
    |> Map.merge(attrs)
    |> create_assignment()
  end

  @doc """
  Archives an assignment by setting its status to closed.

  ## Examples

      iex> archive_assignment(assignment)
      {:ok, %Assignment{status: "closed"}}

  """
  @spec archive_assignment(Assignment.t()) ::
          {:ok, Assignment.t()} | {:error, Ecto.Changeset.t()}
  def archive_assignment(%Assignment{} = assignment) do
    update_assignment(assignment, %{
      status: "closed",
      closed_at: DateTime.utc_now() |> DateTime.truncate(:second)
    })
  end

  @doc """
  Links a specification artifact to an assignment.
  """
  def add_spec_to_assignment(assignment_id, artifact_id) do
    alias Kriterion.Assignments.AssignmentSpec
    
    %AssignmentSpec{}
    |> AssignmentSpec.changeset(%{
      assignment_id: assignment_id,
      artifact_id: artifact_id,
      active: true
    })
    |> Repo.insert()
  end

  @doc """
  Links a context artifact to an assignment.
  """
  def add_context_to_assignment(assignment_id, artifact_id, category \\ "general") do
    alias Kriterion.Assignments.AssignmentContextArtifact
    
    %AssignmentContextArtifact{}
    |> AssignmentContextArtifact.changeset(%{
      assignment_id: assignment_id,
      artifact_id: artifact_id,
      category: category,
      active: true
    })
    |> Repo.insert()
  end

  @doc """
  Gets all active spec artifacts for an assignment.
  """
  def list_assignment_specs(assignment_id) do
    alias Kriterion.Assignments.AssignmentSpec
    
    from(s in AssignmentSpec,
      where: s.assignment_id == ^assignment_id and s.active == true,
      preload: [:artifact],
      order_by: [desc: s.inserted_at]
    )
    |> Repo.all()
  end

  @doc """
  Gets all active context artifacts for an assignment.
  """
  def list_assignment_context_artifacts(assignment_id) do
    alias Kriterion.Assignments.AssignmentContextArtifact
    
    from(c in AssignmentContextArtifact,
      where: c.assignment_id == ^assignment_id and c.active == true,
      preload: [:artifact],
      order_by: [desc: c.inserted_at]
    )
    |> Repo.all()
  end
end
