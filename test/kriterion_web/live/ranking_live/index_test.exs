defmodule KriterionWeb.RankingLive.IndexTest do
  use KriterionWeb.ConnCase

  import Phoenix.LiveViewTest

  describe "mount" do
    test "successfully mounts and displays content", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/rankings")

      assert html =~ "Rankings"
      assert html =~ "Rankings view coming soon"
    end

    test "displays navigation header", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/rankings")

      assert html =~ "Kriterion"
      assert html =~ "Unlocked"
      assert html =~ "Assignments"
      assert html =~ "Audit Log"
    end

    test "Rankings tab is highlighted", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/rankings")

      rankings_link = element(view, "a", "Rankings")
      assert render(rankings_link) =~ "text-blue-600"
      assert render(rankings_link) =~ "bg-blue-50"
    end
  end

  describe "lock functionality" do
    test "clicking lock button redirects to unlock page", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/rankings")

      view
      |> element("button[title='Lock Application']")
      |> render_click()

      assert_redirected(view, ~p"/unlock")
    end
  end
end
