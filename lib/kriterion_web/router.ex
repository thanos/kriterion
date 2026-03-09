defmodule KriterionWeb.Router do
  use KriterionWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {KriterionWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", KriterionWeb do
    pipe_through :browser

    live "/", AssignmentLive.Index
    live "/bootstrap", BootstrapLive
    live "/unlock", UnlockLive
    live "/assignments/new", AssignmentLive.New
    live "/assignments/:id", AssignmentLive.Show
    live "/assignments/:id/edit", AssignmentLive.Edit
    live "/assignments/:assignment_id/candidates/new", CandidateLive.New
    live "/assignments/:assignment_id/candidates/:id", CandidateLive.Show
    live "/rankings", RankingLive.Index
    live "/audit", AuditLive.Index
  end

  # Other scopes may use custom stacks.
  # scope "/api", KriterionWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:kriterion, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: KriterionWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
