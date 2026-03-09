defmodule KriterionWeb.UnlockLiveTest do
  use KriterionWeb.ConnCase

  import Phoenix.LiveViewTest

  describe "mount" do
    test "successfully mounts with initial state", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/unlock")

      assert html =~ "Kriterion is Locked"
      assert html =~ "Enter your master password"
      assert html =~ "Master Password"
      assert html =~ "Unlock"

      assert view
             |> element("input[name='password']")
             |> has_element?()
    end

    test "displays security messaging", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/unlock")

      assert html =~ "Your data is encrypted and protected"
    end

    test "password input has autofocus", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/unlock")

      assert html =~ ~r/autofocus/
    end
  end

  describe "password visibility toggle" do
    test "toggles password visibility", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/unlock")

      assert html =~ ~r/type="password"/

      view
      |> element("button[phx-click='toggle_password']")
      |> render_click()

      updated_html = render(view)
      assert updated_html =~ ~r/type="text"/

      view
      |> element("button[phx-click='toggle_password']")
      |> render_click()

      final_html = render(view)
      assert final_html =~ ~r/type="password"/
    end
  end

  describe "unlock submission" do
    test "redirects to home on successful unlock", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/unlock")

      assert view
             |> form("form", %{password: "anypassword"})
             |> render_submit()

      assert_redirected(view, ~p"/")
    end
  end
end
