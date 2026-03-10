defmodule KriterionWeb.CandidateLive.New do
  @moduledoc """
  LiveView for creating a new candidate within an assignment.
  """
  use KriterionWeb, :live_view

  alias Kriterion.Assignments
  alias Kriterion.Candidates
  alias Kriterion.Candidates.Candidate

  def mount(%{"assignment_id" => assignment_id}, _session, socket) do
    assignment = Assignments.get_assignment!(assignment_id)
    changeset = Candidates.change_candidate(%Candidate{assignment_id: String.to_integer(assignment_id)})

    {:ok,
     socket
     |> assign(:assignment, assignment)
     |> assign(:current_user, socket.assigns.current_scope.user)
     |> assign(:page_title, "New Candidate")
     |> assign(:form, to_form(changeset))}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="assignments" current_user={@current_user} />

      <main class="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="mb-6">
          <.link
            navigate={~p"/assignments/#{@assignment.id}"}
            class="inline-flex items-center gap-2 text-sm text-slate-600 hover:text-slate-900"
          >
            <.icon name="hero-arrow-left" class="w-4 h-4" />
            Back to Assignment
          </.link>
          <h2 class="text-2xl font-bold text-slate-900 tracking-tight mt-2">
            Add Candidate to {@assignment.title}
          </h2>
        </div>

        <div class="bg-white rounded-lg border border-slate-200 shadow-sm p-6">
          <.form for={@form} id="candidate-form" phx-change="validate" phx-submit="save">
            <div class="space-y-6">
              <div>
                <.input field={@form[:display_name]} type="text" label="Candidate Name" required />
              </div>

              <div>
                <.input
                  field={@form[:external_reference]}
                  type="text"
                  label="External Reference (Optional)"
                  placeholder="e.g., LinkedIn profile, application ID"
                />
              </div>

              <div>
                <.input
                  field={@form[:notes]}
                  type="textarea"
                  label="Notes (Optional)"
                  placeholder="Any additional information about this candidate"
                />
              </div>

              <div class="flex items-center gap-3">
                <.button type="submit" class="flex-1">
                  Create Candidate
                </.button>
                <.link
                  navigate={~p"/assignments/#{@assignment.id}"}
                  class="px-4 py-2 text-sm font-medium text-slate-700 hover:bg-slate-100 rounded-md transition-colors"
                >
                  Cancel
                </.link>
              </div>
            </div>
          </.form>
        </div>
      </main>
    </div>
    """
  end

  def handle_event("validate", %{"candidate" => candidate_params}, socket) do
    changeset =
      %Candidate{}
      |> Candidates.change_candidate(candidate_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  def handle_event("save", %{"candidate" => candidate_params}, socket) do
    candidate_params =
      Map.put(candidate_params, "assignment_id", socket.assigns.assignment.id)

    case Candidates.create_candidate(candidate_params) do
      {:ok, candidate} ->
        {:noreply,
         socket
         |> put_flash(:info, "Candidate created successfully")
         |> push_navigate(to: ~p"/assignments/#{socket.assigns.assignment.id}/candidates/#{candidate.id}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end
end
