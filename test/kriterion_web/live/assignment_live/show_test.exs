defmodule KriterionWeb.AssignmentLive.ShowTest do
  use KriterionWeb.ConnCase

  import Phoenix.LiveViewTest

  alias Kriterion.Assignments

  defp create_assignment do
    {:ok, assignment} =
      Assignments.create_assignment(%{
        title: "Test Assignment",
        description: "Test description"
      })

    assignment
  end

  describe "mount" do
    test "successfully mounts with assignment ID", %{conn: conn} do
      assignment = create_assignment()
      {:ok, _view, html} = live(conn, ~p"/assignments/#{assignment.id}")

      assert html =~ "Test Assignment"
      assert html =~ "Overview"
      assert html =~ "Specification"
      assert html =~ "Context"
    end

    test "displays back navigation", %{conn: conn} do
      assignment = create_assignment()
      {:ok, view, _html} = live(conn, ~p"/assignments/#{assignment.id}")

      assert view |> element("a", "Back to Assignments") |> has_element?()
    end

    test "displays navigation header", %{conn: conn} do
      assignment = create_assignment()
      {:ok, _view, html} = live(conn, ~p"/assignments/#{assignment.id}")

      assert html =~ "Kriterion"
      assert html =~ "Unlocked"
    end
  end

  describe "tabs" do
    test "switches between tabs", %{conn: conn} do
      assignment = create_assignment()
      {:ok, view, _html} = live(conn, ~p"/assignments/#{assignment.id}")

      view |> element("button", "Specification") |> render_click()
      assert render(view) =~ "Upload the main specification document"

      view |> element("button", "Context") |> render_click()
      assert render(view) =~ "Upload supporting context documents"

      view |> element("button", "Overview") |> render_click()
      assert render(view) =~ "Test description"
    end
  end

  describe "lock functionality" do
    test "clicking lock button redirects to unlock page", %{conn: conn} do
      assignment = create_assignment()
      {:ok, view, _html} = live(conn, ~p"/assignments/#{assignment.id}")

      view
      |> element("button[title='Lock Application']")
      |> render_click()

      assert_redirected(view, ~p"/unlock")
    end
  end
end
