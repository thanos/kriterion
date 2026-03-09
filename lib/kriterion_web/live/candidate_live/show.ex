defmodule KriterionWeb.CandidateLive.Show do
  @moduledoc """
  LiveView for viewing candidate details.
  """
  use KriterionWeb, :live_view

  alias Kriterion.Candidates

  def mount(%{"assignment_id" => assignment_id, "id" => id}, _session, socket) do
    candidate = Candidates.get_candidate_with_assignment!(id)

    {:ok,
     socket
     |> assign(:candidate, candidate)
     |> assign(:assignment_id, assignment_id)
     |> assign(:page_title, candidate.display_name)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="assignments" />

      <main class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="mb-6">
          <.link navigate={~p"/assignments/#{@assignment_id}"} class="inline-flex items-center gap-2 text-sm text-slate-600 hover:text-slate-900">
            <.icon name="hero-arrow-left" class="w-4 h-4" />
            Back to Assignment
          </.link>
        </div>

        <div class="bg-white rounded-lg border border-slate-200 shadow-sm p-8">
          <div class="flex items-start justify-between mb-6">
            <div>
              <h2 class="text-2xl font-bold text-slate-900 tracking-tight mb-2">
                {@candidate.display_name}
              </h2>
              <p class="text-sm text-slate-600">
                Added to {@candidate.assignment.title}
              </p>
            </div>
            <span class={"inline-flex px-3 py-1.5 text-sm font-medium rounded-full #{status_color(@candidate.status)}"}>
              {String.capitalize(@candidate.status)}
            </span>
          </div>

          <div class="space-y-6">
            <%= if @candidate.external_reference do %>
              <div>
                <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">External Reference</h3>
                <p class="text-slate-700">{@candidate.external_reference}</p>
              </div>
            <% end %>

            <%= if @candidate.notes do %>
              <div>
                <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">Notes</h3>
                <p class="text-slate-700 leading-relaxed">{@candidate.notes}</p>
              </div>
            <% end %>

            <div>
              <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">Timeline</h3>
              <div class="space-y-2 text-sm text-slate-600">
                <p>Created: {format_date(@candidate.inserted_at)}</p>
                <p>Last updated: {format_date(@candidate.updated_at)}</p>
              </div>
            </div>

            <div class="pt-6">
              <h3 class="text-lg font-semibold text-slate-900 mb-4">Artifacts & Analysis</h3>
              <p class="text-slate-600">Coming soon: Resume upload, analysis results, and scoring...</p>
            </div>
          </div>
        </div>
      </main>
    </div>
    """
  end

  def handle_event("lock", _, socket) do
    {:noreply, push_navigate(socket, to: ~p"/unlock")}
  end

  defp status_color("pending"), do: "bg-slate-100 text-slate-700"
  defp status_color("analyzing"), do: "bg-blue-100 text-blue-700"
  defp status_color("analyzed"), do: "bg-emerald-100 text-emerald-700"
  defp status_color("rejected"), do: "bg-red-100 text-red-700"
  defp status_color(_), do: "bg-slate-100 text-slate-700"

  defp format_date(%NaiveDateTime{} = naive_dt) do
    datetime = DateTime.from_naive!(naive_dt, "Etc/UTC")
    Calendar.strftime(datetime, "%B %d, %Y at %I:%M %p")
  end
end
