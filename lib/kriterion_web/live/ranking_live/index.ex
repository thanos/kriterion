defmodule KriterionWeb.RankingLive.Index do
  use KriterionWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Rankings")}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="rankings" />

      <main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <h2 class="text-2xl font-bold text-slate-900 tracking-tight mb-6">
          Rankings
        </h2>
        <div class="bg-white rounded-lg border border-slate-200 p-8 text-center">
          <p class="text-slate-600">Rankings view coming soon...</p>
        </div>
      </main>
    </div>
    """
  end

  def handle_event("lock", _, socket) do
    {:noreply, push_navigate(socket, to: ~p"/unlock")}
  end
end
