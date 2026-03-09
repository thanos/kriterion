defmodule KriterionWeb.PageControllerTest do
  use KriterionWeb.ConnCase

  test "GET / redirects to assignment live index", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Assignments"
  end
end
