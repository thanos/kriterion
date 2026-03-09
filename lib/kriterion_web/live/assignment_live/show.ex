defmodule KriterionWeb.AssignmentLive.Show do
  use KriterionWeb, :live_view

  def mount(%{"id" => id}, _session, socket) do
    {:ok, assign(socket, assignment_id: id, page_title: "Assignment Detail")}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="assignments" />

      <main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="mb-6">
          <.link navigate={~p"/"} class="inline-flex items-center gap-2 text-sm text-slate-600 hover:text-slate-900">
            <.icon name="hero-arrow-left" class="w-4 h-4" />
            Back to Assignments
          </.link>
        </div>

        <h2 class="text-2xl font-bold text-slate-900 tracking-tight mb-6">
          Assignment Detail
        </h2>
        <div class="bg-white rounded-lg border border-slate-200 p-8 text-center">
          <p class="text-slate-600">Assignment #{@assignment_id} detail view coming soon...</p>
        </div>
      </main>
    </div>
    """
  end

  def handle_event("lock", _, socket) do
    {:noreply, push_navigate(socket, to: ~p"/unlock")}
  end
end
