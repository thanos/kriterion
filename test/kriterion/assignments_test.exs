defmodule Kriterion.AssignmentsTest do
  use Kriterion.DataCase

  alias Kriterion.Assignments
  alias Kriterion.Assignments.Assignment

  describe "list_assignments/0" do
    test "returns all assignments" do
      assignment = insert_assignment()
      assert Assignments.list_assignments() == [assignment]
    end

    test "returns empty list when no assignments" do
      assert Assignments.list_assignments() == []
    end
  end

  describe "list_assignments_by_status/1" do
    test "returns only assignments with matching status" do
      active = insert_assignment(%{status: "active"})
      _draft = insert_assignment(%{status: "draft"})
      _closed = insert_assignment(%{status: "closed"})

      result = Assignments.list_assignments_by_status("active")
      assert length(result) == 1
      assert hd(result).id == active.id
    end

    test "returns empty list when no matches" do
      insert_assignment(%{status: "draft"})
      assert Assignments.list_assignments_by_status("active") == []
    end
  end

  describe "get_assignment!/1" do
    test "returns the assignment with given id" do
      assignment = insert_assignment()
      assert Assignments.get_assignment!(assignment.id).id == assignment.id
    end

    test "raises when assignment not found" do
      assert_raise Ecto.NoResultsError, fn ->
        Assignments.get_assignment!(999_999)
      end
    end
  end

  describe "create_assignment/1" do
    test "creates assignment with valid data" do
      attrs = %{title: "Senior Engineer"}
      assert {:ok, %Assignment{} = assignment} = Assignments.create_assignment(attrs)
      assert assignment.title == "Senior Engineer"
      assert assignment.status == "draft"
      assert assignment.domain_type == "recruitment"
    end

    test "returns error changeset with invalid data" do
      assert {:error, %Ecto.Changeset{}} = Assignments.create_assignment(%{title: nil})
    end

    test "validates status inclusion" do
      {:error, changeset} = Assignments.create_assignment(%{title: "Test", status: "invalid"})
      assert "is invalid" in errors_on(changeset).status
    end

    test "validates domain_type inclusion" do
      {:error, changeset} =
        Assignments.create_assignment(%{title: "Test", domain_type: "invalid"})

      assert "is invalid" in errors_on(changeset).domain_type
    end

    test "validates title length" do
      {:error, changeset} = Assignments.create_assignment(%{title: ""})
      assert "can't be blank" in errors_on(changeset).title
    end
  end

  describe "update_assignment/2" do
    test "updates assignment with valid data" do
      assignment = insert_assignment()
      update_attrs = %{title: "Updated Title", status: "active"}

      assert {:ok, %Assignment{} = updated} =
               Assignments.update_assignment(assignment, update_attrs)

      assert updated.title == "Updated Title"
      assert updated.status == "active"
    end

    test "returns error changeset with invalid data" do
      assignment = insert_assignment()
      assert {:error, %Ecto.Changeset{}} = Assignments.update_assignment(assignment, %{title: nil})
    end
  end

  describe "delete_assignment/1" do
    test "deletes the assignment" do
      assignment = insert_assignment()
      assert {:ok, %Assignment{}} = Assignments.delete_assignment(assignment)
      assert_raise Ecto.NoResultsError, fn -> Assignments.get_assignment!(assignment.id) end
    end
  end

  describe "change_assignment/2" do
    test "returns a changeset" do
      assignment = insert_assignment()
      assert %Ecto.Changeset{} = Assignments.change_assignment(assignment)
    end

    test "returns a changeset with attributes" do
      assignment = insert_assignment()
      changeset = Assignments.change_assignment(assignment, %{title: "New Title"})
      assert changeset.changes.title == "New Title"
    end
  end

  describe "clone_assignment/2" do
    test "clones assignment with default attributes" do
      source = insert_assignment(%{title: "Original", status: "active"})
      assert {:ok, %Assignment{} = cloned} = Assignments.clone_assignment(source)

      assert cloned.id != source.id
      assert cloned.title == "Original"
      assert cloned.status == "draft"
      assert cloned.cloned_from_assignment_id == source.id
    end

    test "clones assignment with attribute overrides" do
      source = insert_assignment(%{title: "Original"})

      assert {:ok, %Assignment{} = cloned} =
               Assignments.clone_assignment(source, %{title: "Cloned Title"})

      assert cloned.title == "Cloned Title"
      assert cloned.cloned_from_assignment_id == source.id
    end
  end

  describe "archive_assignment/1" do
    test "sets status to closed and sets closed_at" do
      assignment = insert_assignment(%{status: "active"})
      assert {:ok, %Assignment{} = archived} = Assignments.archive_assignment(assignment)

      assert archived.status == "closed"
      assert archived.closed_at != nil
    end
  end

  defp insert_assignment(attrs \\ %{}) do
    default_attrs = %{
      title: "Test Assignment #{System.unique_integer([:positive])}"
    }

    {:ok, assignment} =
      default_attrs
      |> Map.merge(attrs)
      |> Assignments.create_assignment()

    assignment
  end
end
