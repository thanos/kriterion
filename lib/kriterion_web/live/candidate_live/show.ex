defmodule KriterionWeb.CandidateLive.Show do
  @moduledoc """
  LiveView for viewing candidate details and assessment.
  """
  use KriterionWeb, :live_view

  alias Kriterion.Candidates
  alias Kriterion.Analysis

  def mount(%{"assignment_id" => _assignment_id, "id" => id}, _session, socket) do
    candidate = Candidates.get_candidate_with_assignment!(id)
    assessment = Analysis.get_candidate_assessment(candidate.id)

    {:ok,
     socket
     |> assign(:candidate, candidate)
     |> assign(:assignment, candidate.assignment)
     |> assign(:assessment, assessment)
     |> assign(:current_user, socket.assigns.current_scope.user)
     |> assign(:page_title, candidate.display_name)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="assignments" current_user={@current_user} />

      <main class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="mb-6">
          <.link
            navigate={~p"/assignments/#{@assignment.id}"}
            class="inline-flex items-center gap-2 text-sm text-slate-600 hover:text-slate-900"
          >
            <.icon name="hero-arrow-left" class="w-4 h-4" />
            Back to Assignment
          </.link>
        </div>

        <div class="bg-white rounded-lg border border-slate-200 shadow-sm p-6">
          <div class="flex items-start justify-between mb-6">
            <div>
              <h2 class="text-2xl font-bold text-slate-900 tracking-tight">
                {@candidate.display_name}
              </h2>
              <p class="text-sm text-slate-600 mt-1">
                for {@assignment.title}
              </p>
            </div>
            <span class={"inline-flex px-3 py-1 text-sm font-medium rounded-full #{status_color(@candidate.status)}"}>
              {String.capitalize(@candidate.status)}
            </span>
          </div>

          <%= if @candidate.external_reference do %>
            <div class="mb-4">
              <span class="text-sm font-medium text-slate-700">Reference:</span>
              <span class="text-sm text-slate-600 ml-2">{@candidate.external_reference}</span>
            </div>
          <% end %>

          <%= if @candidate.notes do %>
            <div class="mb-6">
              <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">
                Notes
              </h3>
              <p class="text-slate-700 whitespace-pre-wrap">{@candidate.notes}</p>
            </div>
          <% end %>

          <%= if @assessment do %>
            <div class="border-t border-slate-200 pt-6">
              <h3 class="text-lg font-semibold text-slate-900 mb-4">
                Assessment
              </h3>

              <div class="space-y-4">
                <%= if @assessment.summary_short do %>
                  <div>
                    <p class="text-slate-700 font-medium">{@assessment.summary_short}</p>
                  </div>
                <% end %>

                <%= if @assessment.total_score do %>
                  <div class="flex items-center gap-3">
                    <span class="text-sm font-medium text-slate-700">Overall Score:</span>
                    <span class="text-2xl font-bold text-blue-600">{@assessment.total_score}/100</span>
                  </div>
                <% end %>

                <%= if @assessment.strengths && length(@assessment.strengths) > 0 do %>
                  <div>
                    <h4 class="text-sm font-medium text-emerald-900 mb-2">Strengths</h4>
                    <ul class="list-disc list-inside space-y-1">
                      <%= for strength <- @assessment.strengths do %>
                        <li class="text-sm text-slate-700">{strength}</li>
                      <% end %>
                    </ul>
                  </div>
                <% end %>

                <%= if @assessment.concerns && length(@assessment.concerns) > 0 do %>
                  <div>
                    <h4 class="text-sm font-medium text-amber-900 mb-2">Concerns</h4>
                    <ul class="list-disc list-inside space-y-1">
                      <%= for concern <- @assessment.concerns do %>
                        <li class="text-sm text-slate-700">{concern}</li>
                      <% end %>
                    </ul>
                  </div>
                <% end %>
              </div>
            </div>
          <% else %>
            <div class="border-t border-slate-200 pt-6 text-center">
              <div class="inline-flex items-center justify-center w-16 h-16 bg-slate-100 rounded-full mb-4">
                <.icon name="hero-document-magnifying-glass" class="w-8 h-8 text-slate-400" />
              </div>
              <h3 class="text-lg font-semibold text-slate-900 mb-2">
                No Assessment Yet
              </h3>
              <p class="text-sm text-slate-600 mb-4">
                This candidate hasn't been analyzed yet.
              </p>
              <%= if @candidate.status == "pending" do %>
                <button
                  phx-click="analyze"
                  class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md transition-colors"
                >
                  Analyze Candidate
                </button>
              <% end %>
            </div>
          <% end %>
        </div>
      </main>
    </div>
    """
  end

  def handle_event("analyze", _, socket) do
    if Kriterion.LLM.configured?() do
      %{
        assignment_id: socket.assigns.assignment.id,
        candidate_id: socket.assigns.candidate.id
      }
      |> Kriterion.Workers.CandidateAnalyzeWorker.new()
      |> Oban.insert()

      Candidates.update_candidate(socket.assigns.candidate, %{status: "analyzing"})

      {:noreply,
       socket
       |> put_flash(:info, "Analysis started for #{socket.assigns.candidate.display_name}")
       |> push_navigate(to: ~p"/assignments/#{socket.assigns.assignment.id}")}
    else
      {:noreply,
       put_flash(
         socket,
         :error,
         "LLM not configured. Set OPENAI_API_KEY environment variable."
       )}
    end
  end

  defp status_color("pending"), do: "bg-slate-100 text-slate-700"
  defp status_color("analyzing"), do: "bg-blue-100 text-blue-700"
  defp status_color("analyzed"), do: "bg-emerald-100 text-emerald-700"
  defp status_color("rejected"), do: "bg-red-100 text-red-700"
  defp status_color(_), do: "bg-slate-100 text-slate-700"
end
