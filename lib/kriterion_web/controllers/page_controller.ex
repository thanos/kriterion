defmodule KriterionWeb.PageController do
  use KriterionWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
