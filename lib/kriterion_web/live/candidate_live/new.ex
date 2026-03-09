defmodule KriterionWeb.CandidateLive.New do
  @moduledoc """
  LiveView for creating a new candidate within an assignment.
  """
  use KriterionWeb, :live_view

  alias Kriterion.Assignments
  alias Kriterion.Candidates
  alias Kriterion.Candidates.Candidate

  @doc """
  Initializes the new candidate form.
  """
  def mount(%{"assignment_id" => assignment_id}, _session, socket) do
    assignment = Assignments.get_assignment!(assignment_id)
    changeset = Candidates.change_candidate(%Candidate{assignment_id: String.to_integer(assignment_id)})

    {:ok,
     socket
     |> assign(:assignment, assignment)
     |> assign(:page_title, "New Candidate")
     |> assign(:form, to_form(changeset))}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="assignments" />

      <main class="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="mb-6">
          <.link navigate={~p"/assignments/#{@assignment.id}"} class="inline-flex items-center gap-2 text-sm text-slate-600 hover:text-slate-900">
            <.icon name="hero-arrow-left" class="w-4 h-4" />
            Back to Assignment
          </.link>
        </div>

        <div class="bg-white rounded-lg border border-slate-200 shadow-sm p-8">
          <h2 class="text-2xl font-bold text-slate-900 tracking-tight mb-2">
            Add New Candidate
          </h2>
          <p class="text-sm text-slate-600 mb-6">
            to {@assignment.title}
          </p>

          <.form for={@form} phx-submit="save" phx-change="validate" class="space-y-6">
            <input type="hidden" name="candidate[assignment_id]" value={@assignment.id} />

            <div>
              <.input
                field={@form[:display_name]}
                type="text"
                label="Candidate Name"
                placeholder="e.g., John Doe"
                required
              />
            </div>

            <div>
              <.input
                field={@form[:external_reference]}
                type="text"
                label="External Reference"
                placeholder="e.g., APP-12345 (optional)"
              />
            </div>

            <div>
              <.input
                field={@form[:notes]}
                type="textarea"
                label="Notes"
                placeholder="Additional notes about this candidate..."
                rows="3"
              />
            </div>

            <div class="flex items-center gap-3 pt-4">
              <button
                type="submit"
                class="px-4 py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md transition-colors"
              >
                Add Candidate
              </button>
              <.link
                navigate={~p"/assignments/#{@assignment.id}"}
                class="px-4 py-2.5 text-slate-700 hover:bg-slate-100 font-medium rounded-md transition-colors"
              >
                Cancel
              </.link>
            </div>
          </.form>
        </div>
      </main>
    </div>
    """
  end

  @doc """
  Handles form validation.
  """
  def handle_event("validate", %{"candidate" => candidate_params}, socket) do
    changeset =
      %Candidate{assignment_id: socket.assigns.assignment.id}
      |> Candidates.change_candidate(candidate_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  @doc """
  Handles form submission to create candidate.
  """
  def handle_event("save", %{"candidate" => candidate_params}, socket) do
    params = Map.put(candidate_params, "assignment_id", socket.assigns.assignment.id)

    case Candidates.create_candidate(params) do
      {:ok, _candidate} ->
        {:noreply,
         socket
         |> put_flash(:info, "Candidate added successfully")
         |> push_navigate(to: ~p"/assignments/#{socket.assigns.assignment.id}?tab=candidates")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  def handle_event("lock", _, socket) do
    {:noreply, push_navigate(socket, to: ~p"/unlock")}
  end
end
