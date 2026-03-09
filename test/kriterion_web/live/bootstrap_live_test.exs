defmodule KriterionWeb.BootstrapLiveTest do
  use KriterionWeb.ConnCase

  import Phoenix.LiveViewTest

  describe "mount" do
    test "successfully mounts with initial form state", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/bootstrap")

      assert html =~ "Welcome to Kriterion"
      assert html =~ "Initial Setup Required"
      assert html =~ "Master Password"
      assert html =~ "Confirm Password"
      assert html =~ "Complete Setup"

      assert view
             |> element("input[name='master_password']")
             |> has_element?()

      assert view
             |> element("input[name='confirm_password']")
             |> has_element?()
    end

    test "displays security warning", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/bootstrap")

      assert html =~ "Your master password cannot be recovered"
    end

    test "displays version information", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/bootstrap")

      assert html =~ "Kriterion v0.1.0"
    end

    test "does not show password strength initially", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/bootstrap")

      refute html =~ "Weak"
      refute html =~ "Strong"
    end

    test "does not show error initially", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/bootstrap")

      refute view |> element(".bg-red-50") |> has_element?()
    end
  end

  describe "password validation" do
    test "updates password strength indicator on input", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/bootstrap")

      view
      |> form("form", %{master_password: "short", confirm_password: ""})
      |> render_change()

      assert render(view) =~ "Weak"

      view
      |> form("form", %{master_password: "thisisalongpassword", confirm_password: ""})
      |> render_change()

      assert render(view) =~ "Strong"
    end

    test "shows different strength levels", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/bootstrap")

      view
      |> form("form", %{master_password: "abc", confirm_password: ""})
      |> render_change()

      assert render(view) =~ "Weak"

      view
      |> form("form", %{master_password: "password12", confirm_password: ""})
      |> render_change()

      assert render(view) =~ "Fair"

      view
      |> form("form", %{master_password: "password123456", confirm_password: ""})
      |> render_change()

      assert render(view) =~ "Good"

      view
      |> form("form", %{master_password: "verylongsecurepassword123456", confirm_password: ""})
      |> render_change()

      assert render(view) =~ "Strong"
    end

    test "clears error on validation", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/bootstrap")

      view
      |> form("form", %{master_password: "short", confirm_password: "different"})
      |> render_submit()

      html = render(view)
      assert html =~ "Passwords do not match" or html =~ "Password must be at least 12 characters"

      view
      |> form("form", %{master_password: "newlongerpassword", confirm_password: ""})
      |> render_change()

      refute render(view) =~ "Passwords do not match"
    end

    test "shows error when passwords don't match", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/bootstrap")

      view
      |> form("form", %{
        master_password: "password123456",
        confirm_password: "different123456"
      })
      |> render_submit()

      assert render(view) =~ "Passwords do not match"
    end

    test "shows error for password too short", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/bootstrap")

      view
      |> form("form", %{master_password: "short", confirm_password: "short"})
      |> render_submit()

      assert render(view) =~ "Password must be at least 12 characters"
    end
  end

  describe "setup submission" do
    test "redirects to home on successful setup", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/bootstrap")

      password = "securepassword123"

      assert view
             |> form("form", %{master_password: password, confirm_password: password})
             |> render_submit()

      assert_redirected(view, ~p"/")
    end

    test "allows exactly 12 character password", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/bootstrap")

      password = "exactly12chr"

      view
      |> form("form", %{master_password: password, confirm_password: password})
      |> render_submit()

      assert_redirected(view, ~p"/")
    end
  end

  describe "UI elements" do
    test "displays brand logo", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/bootstrap")

      assert html =~ "hero-shield-check"
      assert html =~ "bg-blue-600"
    end

    test "displays setup warning badge", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/bootstrap")

      assert html =~ "bg-amber-50"
      assert html =~ "hero-exclamation-triangle"
    end

    test "displays information icon", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/bootstrap")

      assert html =~ "hero-information-circle"
    end
  end
end
