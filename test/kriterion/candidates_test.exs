defmodule Kriterion.CandidatesTest do
  use Kriterion.DataCase

  alias Kriterion.Candidates
  alias Kriterion.Candidates.Candidate
  alias Kriterion.Assignments

  defp create_assignment do
    {:ok, assignment} =
      Assignments.create_assignment(%{
        title: "Test Assignment #{System.unique_integer([:positive])}"
      })

    assignment
  end

  defp create_candidate(assignment, attrs \\ %{}) do
    default_attrs = %{
      assignment_id: assignment.id,
      display_name: "Test Candidate #{System.unique_integer([:positive])}"
    }

    {:ok, candidate} =
      default_attrs
      |> Map.merge(attrs)
      |> Candidates.create_candidate()

    candidate
  end

  describe "list_candidates/1" do
    test "returns all candidates for an assignment" do
      assignment = create_assignment()
      candidate = create_candidate(assignment)

      candidates = Candidates.list_candidates(assignment.id)
      assert length(candidates) == 1
      assert hd(candidates).id == candidate.id
    end

    test "returns empty list when no candidates" do
      assignment = create_assignment()
      assert Candidates.list_candidates(assignment.id) == []
    end

    test "only returns candidates for specified assignment" do
      assignment1 = create_assignment()
      assignment2 = create_assignment()
      _candidate1 = create_candidate(assignment1)
      candidate2 = create_candidate(assignment2)

      candidates = Candidates.list_candidates(assignment2.id)
      assert length(candidates) == 1
      assert hd(candidates).id == candidate2.id
    end
  end

  describe "list_candidates_by_status/2" do
    test "returns only candidates with matching status" do
      assignment = create_assignment()
      _pending = create_candidate(assignment, %{status: "pending"})
      analyzed = create_candidate(assignment, %{status: "analyzed"})

      result = Candidates.list_candidates_by_status(assignment.id, "analyzed")
      assert length(result) == 1
      assert hd(result).id == analyzed.id
    end

    test "returns empty list when no matches" do
      assignment = create_assignment()
      _candidate = create_candidate(assignment, %{status: "pending"})

      assert Candidates.list_candidates_by_status(assignment.id, "analyzed") == []
    end
  end

  describe "get_candidate!/1" do
    test "returns the candidate with given id" do
      assignment = create_assignment()
      candidate = create_candidate(assignment)
      assert Candidates.get_candidate!(candidate.id).id == candidate.id
    end

    test "raises when candidate not found" do
      assert_raise Ecto.NoResultsError, fn ->
        Candidates.get_candidate!(999_999)
      end
    end
  end

  describe "get_candidate_with_assignment!/1" do
    test "returns candidate with preloaded assignment" do
      assignment = create_assignment()
      candidate = create_candidate(assignment)

      result = Candidates.get_candidate_with_assignment!(candidate.id)
      assert result.id == candidate.id
      assert result.assignment.id == assignment.id
    end
  end

  describe "create_candidate/1" do
    test "creates candidate with valid data" do
      assignment = create_assignment()

      attrs = %{
        assignment_id: assignment.id,
        display_name: "Jane Smith",
        external_reference: "APP-123"
      }

      assert {:ok, %Candidate{} = candidate} = Candidates.create_candidate(attrs)
      assert candidate.display_name == "Jane Smith"
      assert candidate.external_reference == "APP-123"
      assert candidate.status == "pending"
    end

    test "returns error changeset with invalid data" do
      assert {:error, %Ecto.Changeset{}} = Candidates.create_candidate(%{display_name: nil})
    end

    test "validates status inclusion" do
      assignment = create_assignment()

      {:error, changeset} =
        Candidates.create_candidate(%{
          assignment_id: assignment.id,
          display_name: "Test",
          status: "invalid"
        })

      assert "is invalid" in errors_on(changeset).status
    end

    test "validates display_name length" do
      assignment = create_assignment()

      {:error, changeset} =
        Candidates.create_candidate(%{
          assignment_id: assignment.id,
          display_name: ""
        })

      assert "can't be blank" in errors_on(changeset).display_name
    end
  end

  describe "update_candidate/2" do
    test "updates candidate with valid data" do
      assignment = create_assignment()
      candidate = create_candidate(assignment)

      update_attrs = %{display_name: "Updated Name", status: "analyzed"}

      assert {:ok, %Candidate{} = updated} =
               Candidates.update_candidate(candidate, update_attrs)

      assert updated.display_name == "Updated Name"
      assert updated.status == "analyzed"
    end

    test "returns error changeset with invalid data" do
      assignment = create_assignment()
      candidate = create_candidate(assignment)

      assert {:error, %Ecto.Changeset{}} =
               Candidates.update_candidate(candidate, %{display_name: nil})
    end
  end

  describe "delete_candidate/1" do
    test "deletes the candidate" do
      assignment = create_assignment()
      candidate = create_candidate(assignment)

      assert {:ok, %Candidate{}} = Candidates.delete_candidate(candidate)
      assert_raise Ecto.NoResultsError, fn -> Candidates.get_candidate!(candidate.id) end
    end
  end

  describe "change_candidate/2" do
    test "returns a changeset" do
      assignment = create_assignment()
      candidate = create_candidate(assignment)

      assert %Ecto.Changeset{} = Candidates.change_candidate(candidate)
    end

    test "returns a changeset with attributes" do
      assignment = create_assignment()
      candidate = create_candidate(assignment)

      changeset = Candidates.change_candidate(candidate, %{display_name: "New Name"})
      assert changeset.changes.display_name == "New Name"
    end
  end

  describe "count_candidates/1" do
    test "counts candidates for an assignment" do
      assignment = create_assignment()
      _candidate1 = create_candidate(assignment)
      _candidate2 = create_candidate(assignment)

      assert Candidates.count_candidates(assignment.id) == 2
    end

    test "returns 0 when no candidates" do
      assignment = create_assignment()
      assert Candidates.count_candidates(assignment.id) == 0
    end
  end
end
