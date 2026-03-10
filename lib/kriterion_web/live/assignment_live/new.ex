defmodule KriterionWeb.AssignmentLive.New do
  @moduledoc """
  LiveView for creating a new assignment.
  """
  use KriterionWeb, :live_view

  alias Kriterion.Assignments
  alias Kriterion.Assignments.Assignment

  @doc """
  Initializes the new assignment form.
  """
  def mount(_params, _session, socket) do
    changeset = Assignments.change_assignment(%Assignment{})

    {:ok,
     socket
     |> assign(:page_title, "New Assignment")
     |> assign(:current_user, socket.assigns.current_scope.user)
     |> assign(:form, to_form(changeset))}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="assignments" current_user={@current_user} />

      <main class="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="mb-6">
          <.link navigate={~p"/"} class="inline-flex items-center gap-2 text-sm text-slate-600 hover:text-slate-900">
            <.icon name="hero-arrow-left" class="w-4 h-4" />
            Back to Assignments
          </.link>
        </div>

        <div class="bg-white rounded-lg border border-slate-200 shadow-sm p-8">
          <h2 class="text-2xl font-bold text-slate-900 tracking-tight mb-6">
            Create New Assignment
          </h2>

          <.form for={@form} phx-submit="save" phx-change="validate" class="space-y-6">
            <div>
              <.input
                field={@form[:title]}
                type="text"
                label="Title"
                placeholder="e.g., Senior Backend Engineer"
                required
              />
            </div>

            <div>
              <.input
                field={@form[:domain_type]}
                type="select"
                label="Domain Type"
                options={[
                  {"Recruitment", "recruitment"},
                  {"Procurement", "procurement"},
                  {"Generic Evaluation", "generic"}
                ]}
              />
            </div>

            <div>
              <.input
                field={@form[:description]}
                type="textarea"
                label="Description"
                placeholder="Describe the evaluation criteria and goals..."
                rows="4"
              />
            </div>

            <div>
              <.input
                field={@form[:notes]}
                type="textarea"
                label="Notes"
                placeholder="Internal notes..."
                rows="3"
              />
            </div>

            <div class="flex items-center gap-3 pt-4">
              <button
                type="submit"
                class="px-4 py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md transition-colors"
              >
                Create Assignment
              </button>
              <.link
                navigate={~p"/"}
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
  def handle_event("validate", %{"assignment" => assignment_params}, socket) do
    changeset =
      %Assignment{}
      |> Assignments.change_assignment(assignment_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  @doc """
  Handles form submission to create assignment.
  """
  def handle_event("save", %{"assignment" => assignment_params}, socket) do
    assignment_params = Map.put(assignment_params, "user_id", socket.assigns.current_scope.user.id)
    case Assignments.create_assignment(assignment_params) do
      {:ok, assignment} ->
        {:noreply,
         socket
         |> put_flash(:info, "Assignment created successfully")
         |> push_navigate(to: ~p"/assignments/#{assignment.id}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

end
