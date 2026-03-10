defmodule KriterionWeb.Router do
  use KriterionWeb, :router
  import KriterionWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {KriterionWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", KriterionWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [{KriterionWeb.UserAuth, :require_authenticated}] do
      
      live "/", AssignmentLive.Index
      live "/assignments/new", AssignmentLive.New
      live "/assignments/:id", AssignmentLive.Show
      live "/assignments/:id/edit", AssignmentLive.Edit
      live "/assignments/:assignment_id/candidates/new", CandidateLive.New
      live "/assignments/:assignment_id/candidates/:id", CandidateLive.Show
      live "/rankings", RankingLive.Index
      live "/audit", AuditLive.Index
      
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email
    end

    post "/users/update-password", UserSessionController, :update_password
  end

  scope "/", KriterionWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{KriterionWeb.UserAuth, :mount_current_scope}] do
      live "/users/register", UserLive.Registration, :new
      live "/users/log-in", UserLive.Login, :new
      live "/users/log-in/:token", UserLive.Confirmation, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end

  if Application.compile_env(:kriterion, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: KriterionWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
