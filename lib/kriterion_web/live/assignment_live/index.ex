defmodule KriterionWeb.AssignmentLive.Index do
  @moduledoc """
  LiveView for the main assignments list page.

  Displays all assignments with filtering capabilities (Active, Draft, Closed, All)
  and provides navigation to create new assignments or view existing ones.
  """
  use KriterionWeb, :live_view

  alias Kriterion.Assignments

  @doc """
  Initializes the assignments index, loads assignments based on filter.
  """
  def mount(_params, _session, socket) do
    user_id = socket.assigns.current_scope.user.id
    assignments = load_assignments(user_id, "active")

    {:ok,
     socket
     |> assign(:assignments, assignments)
     |> assign(:filter, "active")
     |> assign(:current_user, socket.assigns.current_scope.user)
     |> assign(:page_title, "Assignments")}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="assignments" current_user={@current_user} />

      <main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="flex items-center justify-between mb-6">
          <div>
            <h2 class="text-2xl font-bold text-slate-900 tracking-tight">
              Assignments
            </h2>
            <p class="mt-1 text-sm text-slate-600">
              Manage evaluation workspaces and candidate pipelines
            </p>
          </div>

          <button class="inline-flex items-center gap-2 px-4 py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md transition-colors" phx-click="new_assignment">
            <.icon name="hero-plus" class="w-5 h-5" />
            New Assignment
          </button>
        </div>

        <div class="flex items-center gap-2 mb-6">
          <button
            phx-click="filter"
            phx-value-filter="active"
            class={[
              "px-4 py-2 text-sm font-medium rounded-md transition-colors",
              if(@filter == "active",
                do: "bg-blue-600 text-white",
                else: "bg-white text-slate-700 hover:bg-slate-50 border border-slate-200"
              )
            ]}
          >
            Active
          </button>
          <button
            phx-click="filter"
            phx-value-filter="draft"
            class={[
              "px-4 py-2 text-sm font-medium rounded-md transition-colors",
              if(@filter == "draft",
                do: "bg-blue-600 text-white",
                else: "bg-white text-slate-700 hover:bg-slate-50 border border-slate-200"
              )
            ]}
          >
            Draft
          </button>
          <button
            phx-click="filter"
            phx-value-filter="closed"
            class={[
              "px-4 py-2 text-sm font-medium rounded-md transition-colors",
              if(@filter == "closed",
                do: "bg-blue-600 text-white",
                else: "bg-white text-slate-700 hover:bg-slate-50 border border-slate-200"
              )
            ]}
          >
            Closed
          </button>
          <button
            phx-click="filter"
            phx-value-filter="all"
            class={[
              "px-4 py-2 text-sm font-medium rounded-md transition-colors",
              if(@filter == "all",
                do: "bg-blue-600 text-white",
                else: "bg-white text-slate-700 hover:bg-slate-50 border border-slate-200"
              )
            ]}
          >
            All
          </button>
        </div>

        <%= if @assignments == [] do %>
          <div class="text-center py-16 bg-white rounded-lg border-2 border-dashed border-slate-200">
            <div class="inline-flex items-center justify-center w-16 h-16 bg-slate-100 rounded-full mb-4">
              <.icon name="hero-folder-open" class="w-8 h-8 text-slate-400" />
            </div>
            <h3 class="text-lg font-semibold text-slate-900 mb-2">
              No assignments yet
            </h3>
            <p class="text-sm text-slate-600 mb-6 max-w-md mx-auto">
              Create your first assignment to start evaluating candidates with AI-assisted analysis.
            </p>
            <button class="inline-flex items-center gap-2 px-4 py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md transition-colors" phx-click="new_assignment">
              <.icon name="hero-plus" class="w-5 h-5" />
              Create First Assignment
            </button>
          </div>
        <% else %>
          <div class="space-y-4">
            <%= for assignment <- @assignments do %>
              <div class="bg-white rounded-lg border border-slate-200 shadow-sm hover:shadow-md transition-shadow p-6">
                <div class="flex items-start justify-between mb-3">
                  <div class="flex items-center gap-3">
                    <div class={"w-2 h-2 rounded-full #{status_color(assignment.status)}"}></div>
                    <h3 class="text-lg font-semibold text-slate-900">
                      {assignment.title}
                    </h3>
                  </div>
                  <span class={"inline-flex px-2.5 py-1 text-xs font-medium rounded-full #{status_badge_color(assignment.status)}"}>
                    {String.capitalize(assignment.status)}
                  </span>
                </div>

                <%= if assignment.description do %>
                  <p class="text-sm text-slate-600 mb-4 line-clamp-2">
                    {assignment.description}
                  </p>
                <% end %>

                <div class="flex items-center gap-4 text-sm text-slate-600 mb-4">
                  <span class="flex items-center gap-1.5">
                    <.icon name="hero-briefcase" class="w-4 h-4" />
                    {assignment.domain_type}
                  </span>
                  <span class="flex items-center gap-1.5">
                    <.icon name="hero-clock" class="w-4 h-4" />
                    {format_date(assignment.updated_at)}
                  </span>
                </div>

                <div class="flex items-center gap-2">
                  <.link
                    navigate={~p"/assignments/#{assignment.id}"}
                    class="px-4 py-2 text-sm font-medium text-blue-600 hover:bg-blue-50 rounded-md transition-colors"
                  >
                    View
                  </.link>
                  <.link
                    navigate={~p"/assignments/#{assignment.id}/edit"}
                    class="px-4 py-2 text-sm font-medium text-slate-700 hover:bg-slate-100 rounded-md transition-colors"
                  >
                    Edit
                  </.link>
                </div>
              </div>
            <% end %>
          </div>
        <% end %>
      </main>
    </div>
    """
  end

  @doc """
  Handles navigation to new assignment form.
  """
  def handle_event("new_assignment", _, socket) do
    {:noreply, push_navigate(socket, to: ~p"/assignments/new")}
  end

  @doc """
  Handles filter button clicks to update the active filter and reload assignments.
  """
  def handle_event("filter", %{"filter" => filter}, socket) do
    user_id = socket.assigns.current_user.id
    assignments = load_assignments(user_id, filter)
    {:noreply, socket |> assign(:filter, filter) |> assign(:assignments, assignments)}
  end

  defp load_assignments(user_id, "all"), do: Assignments.list_assignments(user_id)
  defp load_assignments(user_id, status), do: Assignments.list_assignments_by_status(user_id, status)

  defp status_color("active"), do: "bg-emerald-500"
  defp status_color("draft"), do: "bg-amber-500"
  defp status_color("closed"), do: "bg-slate-400"
  defp status_color(_), do: "bg-slate-400"

  defp status_badge_color("active"), do: "bg-emerald-50 text-emerald-700 border border-emerald-200"
  defp status_badge_color("draft"), do: "bg-amber-50 text-amber-700 border border-amber-200"
  defp status_badge_color("closed"), do: "bg-slate-100 text-slate-700 border border-slate-200"
  defp status_badge_color(_), do: "bg-slate-100 text-slate-700 border border-slate-200"

  defp format_date(%NaiveDateTime{} = naive_dt) do
    datetime = DateTime.from_naive!(naive_dt, "Etc/UTC")
    format_date(datetime)
  end

  defp format_date(%DateTime{} = datetime) do
    case DateTime.diff(DateTime.utc_now(), datetime, :second) do
      diff when diff < 60 -> "just now"
      diff when diff < 3600 -> "#{div(diff, 60)}m ago"
      diff when diff < 86400 -> "#{div(diff, 3600)}h ago"
      diff when diff < 604800 -> "#{div(diff, 86400)}d ago"
      _ -> Calendar.strftime(datetime, "%b %d, %Y")
    end
  end
end
# Documentation added inline
