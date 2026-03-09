defmodule KriterionWeb.AuditLive.IndexTest do
  use KriterionWeb.ConnCase

  import Phoenix.LiveViewTest

  describe "mount" do
    test "successfully mounts and displays content", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/audit")

      assert html =~ "Audit Log"
      assert html =~ "Audit log view coming soon"
    end

    test "displays navigation header", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/audit")

      assert html =~ "Kriterion"
      assert html =~ "Unlocked"
      assert html =~ "Assignments"
      assert html =~ "Rankings"
    end

    test "Audit Log tab is highlighted", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/audit")

      audit_link = element(view, "a", "Audit Log")
      assert render(audit_link) =~ "text-blue-600"
      assert render(audit_link) =~ "bg-blue-50"
    end
  end

  describe "lock functionality" do
    test "clicking lock button redirects to unlock page", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/audit")

      view
      |> element("button[title='Lock Application']")
      |> render_click()

      assert_redirected(view, ~p"/unlock")
    end
  end
end
