defmodule KriterionWeb.AssignmentLive.ShowTest do
  use KriterionWeb.ConnCase

  import Phoenix.LiveViewTest

  describe "mount" do
    test "successfully mounts with assignment ID", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/assignments/1")

      assert html =~ "Assignment Detail"
      assert html =~ "Assignment #1"
      assert html =~ "coming soon"
    end

    test "displays back navigation", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/assignments/123")

      assert view |> element("a", "Back to Assignments") |> has_element?()
    end

    test "displays navigation header", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/assignments/1")

      assert html =~ "Kriterion"
      assert html =~ "Unlocked"
    end
  end

  describe "lock functionality" do
    test "clicking lock button redirects to unlock page", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/assignments/1")

      view
      |> element("button[title='Lock Application']")
      |> render_click()

      assert_redirected(view, ~p"/unlock")
    end
  end
end
