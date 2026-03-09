defmodule KriterionWeb.AssignmentLive.IndexTest do
  use KriterionWeb.ConnCase

  import Phoenix.LiveViewTest

  describe "mount" do
    test "successfully mounts and displays header", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/")

      assert html =~ "Kriterion"
      assert html =~ "Assignments"
      assert html =~ "Rankings"
      assert html =~ "Audit Log"
      assert html =~ "Unlocked"
    end

    test "displays page title and description", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/")

      assert html =~ "Manage evaluation workspaces and candidate pipelines"
    end

    test "displays filter buttons", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert view |> element("button", "Active") |> has_element?()
      assert view |> element("button", "Draft") |> has_element?()
      assert view |> element("button", "Closed") |> has_element?()
      assert view |> element("button", "All") |> has_element?()
    end

    test "Active filter is selected by default", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      active_button = element(view, "button", "Active")
      html = render(active_button)
      assert html =~ "bg-blue-600"
    end

    test "initializes with page title", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert page_title(view) =~ "Assignments"
    end
  end

  describe "empty state" do
    test "displays empty state when no assignments", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/")

      assert html =~ "No assignments yet"
      assert html =~ "Create your first assignment"
      assert html =~ "Create First Assignment"
    end

    test "has new assignment button in header", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert view |> element("button", "New Assignment") |> has_element?()
    end

    test "displays helpful onboarding message", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/")

      assert html =~ "AI-assisted analysis"
    end
  end

  describe "filter interaction" do
    test "clicking filter updates active filter", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      view
      |> element("button", "Draft")
      |> render_click()

      draft_button = element(view, "button", "Draft")
      assert render(draft_button) =~ "bg-blue-600"

      view
      |> element("button", "Closed")
      |> render_click()

      closed_button = element(view, "button", "Closed")
      assert render(closed_button) =~ "bg-blue-600"
    end

    test "updates filter state via handle_event", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert render_click(view, "filter", %{"filter" => "draft"})
      assert render(view) =~ "bg-blue-600"

      assert render_click(view, "filter", %{"filter" => "closed"})
      assert render(view) =~ "bg-blue-600"

      assert render_click(view, "filter", %{"filter" => "all"})
      assert render(view) =~ "bg-blue-600"

      assert render_click(view, "filter", %{"filter" => "active"})
      assert render(view) =~ "bg-blue-600"
    end
  end

  describe "lock functionality" do
    test "clicking lock button redirects to unlock page", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      view
      |> element("button[title='Lock Application']")
      |> render_click()

      assert_redirected(view, ~p"/unlock")
    end

    test "lock event handler redirects correctly", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert render_click(view, "lock")
      assert_redirected(view, ~p"/unlock")
    end
  end

  describe "navigation" do
    test "has working navigation links", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert view |> element("a[href='/']") |> has_element?()
      assert view |> element("a[href='/rankings']") |> has_element?()
      assert view |> element("a[href='/audit']") |> has_element?()
    end

    test "assignments link is highlighted", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/")

      assert html =~ "text-blue-600"
      assert html =~ "bg-blue-50"
    end
  end

  describe "UI elements" do
    test "displays settings button", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert view |> element("button .hero-cog-6-tooth") |> has_element?()
    end

    test "displays lock status indicator", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/")

      assert html =~ "Unlocked"
      assert html =~ "bg-emerald-50"
    end

    test "displays brand logo", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/")

      assert html =~ "bg-blue-600"
      assert html =~ "hero-shield-check"
    end
  end
end
