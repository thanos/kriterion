defmodule KriterionWeb.AssignmentLive.Show do
  @moduledoc """
  LiveView for viewing and managing assignment details including artifacts.
  """
  use KriterionWeb, :live_view

  alias Kriterion.Assignments
  alias Kriterion.Artifacts
  alias Kriterion.Candidates

  @doc """
  Initializes the assignment show view with assignment data and candidates.
  """
  def mount(%{"id" => id}, _session, socket) do
    assignment = Assignments.get_assignment!(id)
    candidates = Candidates.list_candidates(assignment.id)
    specs = Assignments.list_assignment_specs(assignment.id)
    context_artifacts = Assignments.list_assignment_context_artifacts(assignment.id)

    {:ok,
     socket
     |> assign(:assignment, assignment)
     |> assign(:candidates, candidates)
     |> assign(:specs, specs)
     |> assign(:context_artifacts, context_artifacts)
     |> assign(:current_user, socket.assigns.current_scope.user)
     |> assign(:page_title, assignment.title)
     |> assign(:active_tab, "overview")
     |> allow_upload(:spec, accept: ~w(.pdf .doc .docx .txt .md), max_entries: 1)
     |> allow_upload(:context, accept: ~w(.pdf .doc .docx .txt .md), max_entries: 5)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.app_header current_page="assignments" current_user={@current_user} />

      <main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="mb-6 flex items-center justify-between">
          <div>
            <.link navigate={~p"/"} class="inline-flex items-center gap-2 text-sm text-slate-600 hover:text-slate-900 mb-2">
              <.icon name="hero-arrow-left" class="w-4 h-4" />
              Back to Assignments
            </.link>
            <div class="flex items-center gap-3">
              <h2 class="text-2xl font-bold text-slate-900 tracking-tight">
                {@assignment.title}
              </h2>
              <span class={"inline-flex px-2.5 py-1 text-xs font-medium rounded-full #{status_badge_color(@assignment.status)}"}>
                {String.capitalize(@assignment.status)}
              </span>
            </div>
            <p class="text-sm text-slate-600 mt-1">
              Created {format_date(@assignment.inserted_at)} • Last updated {format_date(@assignment.updated_at)}
            </p>
          </div>
          <.link
            navigate={~p"/assignments/#{@assignment.id}/edit"}
            class="px-4 py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md transition-colors"
          >
            Edit Assignment
          </.link>
        </div>

        <div class="bg-white rounded-lg border border-slate-200 shadow-sm">
          <div class="border-b border-slate-200">
            <nav class="flex gap-1 px-6" aria-label="Tabs">
              <button
                phx-click="change_tab"
                phx-value-tab="overview"
                class={tab_class(@active_tab, "overview")}
              >
                Overview
              </button>
              <button
                phx-click="change_tab"
                phx-value-tab="spec"
                class={tab_class(@active_tab, "spec")}
              >
                Specification
              </button>
              <button
                phx-click="change_tab"
                phx-value-tab="context"
                class={tab_class(@active_tab, "context")}
              >
                Context
              </button>
              <button
                phx-click="change_tab"
                phx-value-tab="candidates"
                class={tab_class(@active_tab, "candidates")}
              >
                Candidates
              </button>
            </nav>
          </div>

          <div class="p-6">
            <%= case @active_tab do %>
              <% "overview" -> %>
                <div class="space-y-6">
                  <%= if @assignment.description do %>
                    <div>
                      <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">Description</h3>
                      <p class="text-slate-700 leading-relaxed">{@assignment.description}</p>
                    </div>
                  <% end %>

                  <div class="grid grid-cols-2 gap-6">
                    <div>
                      <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">Domain Type</h3>
                      <p class="text-slate-700">{@assignment.domain_type}</p>
                    </div>
                    <div>
                      <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">Status</h3>
                      <p class="text-slate-700">{@assignment.status}</p>
                    </div>
                  </div>

                  <%= if @assignment.notes do %>
                    <div>
                      <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">Notes</h3>
                      <p class="text-slate-700 leading-relaxed">{@assignment.notes}</p>
                    </div>
                  <% end %>
                </div>

              <% "spec" -> %>
                <div>
                  <h3 class="text-lg font-semibold text-slate-900 mb-4">Specification Document</h3>
                  <p class="text-sm text-slate-600 mb-4">
                    Upload the main specification document (job description, project brief, etc.)
                  </p>

                  <div class="border-2 border-dashed border-slate-300 rounded-lg p-8 text-center">
                    <form phx-change="validate_spec" phx-submit="upload_spec">
                      <.live_file_input upload={@uploads.spec} class="hidden" />
                      <label for={@uploads.spec.ref} class="cursor-pointer">
                        <div class="mb-4">
                          <.icon name="hero-document-arrow-up" class="w-12 h-12 text-slate-400 mx-auto" />
                        </div>
                        <p class="text-sm font-medium text-slate-900">Click to upload or drag and drop</p>
                        <p class="text-xs text-slate-500 mt-1">PDF, DOC, DOCX, TXT, or MD (max 10MB)</p>
                      </label>
                    </form>

                    <%= for entry <- @uploads.spec.entries do %>
                      <div class="mt-4 flex items-center justify-between p-3 bg-blue-50 rounded-md">
                        <div class="flex items-center gap-2">
                          <.icon name="hero-document" class="w-5 h-5 text-blue-600" />
                          <span class="text-sm text-blue-900">{entry.client_name}</span>
                        </div>
                        <button
                          type="button"
                          phx-click="cancel_upload"
                          phx-value-ref={entry.ref}
                          class="text-blue-600 hover:text-blue-800"
                        >
                          <.icon name="hero-x-mark" class="w-5 h-5" />
                        </button>
                      </div>
                      <button
                        phx-click="save_spec"
                        class="mt-4 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md"
                      >
                        Upload Specification
                      </button>
                    <% end %>
                  </div>
                </div>

              <% "context" -> %>
                <div>
                  <h3 class="text-lg font-semibold text-slate-900 mb-4">Context Documents</h3>
                  <p class="text-sm text-slate-600 mb-4">
                    Upload supporting context documents (team culture, tech stack, evaluation criteria, etc.)
                  </p>

                  <div class="border-2 border-dashed border-slate-300 rounded-lg p-8 text-center">
                    <form phx-change="validate_context" phx-submit="upload_context">
                      <.live_file_input upload={@uploads.context} class="hidden" />
                      <label for={@uploads.context.ref} class="cursor-pointer">
                        <div class="mb-4">
                          <.icon name="hero-folder-arrow-down" class="w-12 h-12 text-slate-400 mx-auto" />
                        </div>
                        <p class="text-sm font-medium text-slate-900">Click to upload or drag and drop</p>
                        <p class="text-xs text-slate-500 mt-1">PDF, DOC, DOCX, TXT, or MD (up to 5 files)</p>
                      </label>
                    </form>

                    <%= if @uploads.context.entries != [] do %>
                      <div class="mt-4 space-y-2">
                        <%= for entry <- @uploads.context.entries do %>
                          <div class="flex items-center justify-between p-3 bg-slate-50 rounded-md">
                            <div class="flex items-center gap-2">
                              <.icon name="hero-document" class="w-5 h-5 text-slate-600" />
                              <span class="text-sm text-slate-900">{entry.client_name}</span>
                            </div>
                            <button
                              type="button"
                              phx-click="cancel_upload"
                              phx-value-ref={entry.ref}
                              class="text-slate-600 hover:text-slate-800"
                            >
                              <.icon name="hero-x-mark" class="w-5 h-5" />
                            </button>
                          </div>
                        <% end %>
                        <button
                          phx-click="save_context"
                          class="mt-4 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md"
                        >
                          Upload Context Files
                        </button>
                      </div>
                    <% end %>
                  </div>
                </div>

              <% "candidates" -> %>
                <div>
                  <div class="flex items-center justify-between mb-6">
                    <div>
                      <h3 class="text-lg font-semibold text-slate-900">Candidates</h3>
                      <p class="text-sm text-slate-600 mt-1">
                        {@candidates |> length()} candidate(s) in this assignment
                      </p>
                    </div>
                    <button
                      phx-click="new_candidate"
                      class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md transition-colors"
                    >
                      Add Candidate
                    </button>
                  </div>

                  <%= if @candidates == [] do %>
                    <div class="text-center py-12 bg-slate-50 rounded-lg border-2 border-dashed border-slate-200">
                      <div class="inline-flex items-center justify-center w-16 h-16 bg-slate-100 rounded-full mb-4">
                        <.icon name="hero-user-plus" class="w-8 h-8 text-slate-400" />
                      </div>
                      <h4 class="text-lg font-semibold text-slate-900 mb-2">No candidates yet</h4>
                      <p class="text-sm text-slate-600 mb-4">
                        Add your first candidate to start the evaluation process
                      </p>
                      <button
                        phx-click="new_candidate"
                        class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md transition-colors"
                      >
                        Add First Candidate
                      </button>
                    </div>
                  <% else %>
                    <div class="space-y-3">
                      <%= for candidate <- @candidates do %>
                        <div class="flex items-center justify-between p-4 bg-white border border-slate-200 rounded-lg hover:shadow-md transition-shadow">
                          <div class="flex items-center gap-4">
                            <div class="flex items-center justify-center w-10 h-10 bg-blue-100 rounded-full">
                              <.icon name="hero-user" class="w-6 h-6 text-blue-600" />
                            </div>
                            <div>
                              <h4 class="font-medium text-slate-900">{candidate.display_name}</h4>
                              <div class="flex items-center gap-3 mt-1">
                                <span class={"inline-flex px-2 py-0.5 text-xs font-medium rounded-full #{candidate_status_color(candidate.status)}"}>
                                  {String.capitalize(candidate.status)}
                                </span>
                                <span class="text-xs text-slate-500">
                                  Added {format_date(candidate.inserted_at)}
                                </span>
                              </div>
                            </div>
                          </div>
                          <div class="flex items-center gap-2">
                            <%= if candidate.status == "pending" do %>
                              <button
                                phx-click="analyze_candidate"
                                phx-value-id={candidate.id}
                                class="px-3 py-1.5 text-sm font-medium text-emerald-600 hover:bg-emerald-50 rounded-md transition-colors"
                              >
                                Analyze
                              </button>
                            <% end %>
                            <button
                              phx-click="view_candidate"
                              phx-value-id={candidate.id}
                              class="px-3 py-1.5 text-sm font-medium text-blue-600 hover:bg-blue-50 rounded-md transition-colors"
                            >
                              View
                            </button>
                            <button
                              phx-click="delete_candidate"
                              phx-value-id={candidate.id}
                              class="px-3 py-1.5 text-sm font-medium text-red-600 hover:bg-red-50 rounded-md transition-colors"
                            >
                              Delete
                            </button>
                          </div>
                        </div>
                      <% end %>
                    </div>
                  <% end %>
                </div>
            <% end %>
          </div>
        </div>
      </main>
    </div>
    """
  end

  @doc """
  Handles tab navigation.
  """
  def handle_event("change_tab", %{"tab" => tab}, socket) do
    {:noreply, assign(socket, :active_tab, tab)}
  end

  def handle_event("validate_spec", _params, socket) do
    {:noreply, socket}
  end

  def handle_event("validate_context", _params, socket) do
    {:noreply, socket}
  end

  def handle_event("cancel_upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :spec, ref)}
  end

  def handle_event("save_spec", _params, socket) do
    uploaded_files =
      consume_uploaded_entries(socket, :spec, fn %{path: path}, entry ->
        {:ok, artifact} =
          Artifacts.create_artifact(%{
            path: path,
            filename: entry.client_name,
            kind: "spec"
          })

        {:ok, _spec} = Assignments.add_spec_to_assignment(
          socket.assigns.assignment.id,
          artifact.id
        )

        {:ok, artifact}
      end)

    case uploaded_files do
      [_artifact | _] ->
        specs = Assignments.list_assignment_specs(socket.assigns.assignment.id)
        
        {:noreply,
         socket
         |> assign(:specs, specs)
         |> put_flash(:info, "Specification uploaded successfully")
         |> assign(:active_tab, "overview")}

      [] ->
        {:noreply, socket}
    end
  end

  def handle_event("save_context", _params, socket) do
    uploaded_files =
      consume_uploaded_entries(socket, :context, fn %{path: path}, entry ->
        {:ok, artifact} =
          Artifacts.create_artifact(%{
            path: path,
            filename: entry.client_name,
            kind: "context"
          })

        {:ok, _context} = Assignments.add_context_to_assignment(
          socket.assigns.assignment.id,
          artifact.id,
          "general"
        )

        {:ok, artifact}
      end)

    context_artifacts = Assignments.list_assignment_context_artifacts(socket.assigns.assignment.id)

    {:noreply,
     socket
     |> assign(:context_artifacts, context_artifacts)
     |> put_flash(:info, "#{length(uploaded_files)} context file(s) uploaded successfully")
     |> assign(:active_tab, "overview")}
  end

  def handle_event("new_candidate", _, socket) do
    {:noreply, push_navigate(socket, to: ~p"/assignments/#{socket.assigns.assignment.id}/candidates/new")}
  end

  def handle_event("view_candidate", %{"id" => id}, socket) do
    {:noreply, push_navigate(socket, to: ~p"/assignments/#{socket.assigns.assignment.id}/candidates/#{id}")}
  end

  def handle_event("analyze_candidate", %{"id" => id}, socket) do
    candidate = Candidates.get_candidate!(id)

    if Kriterion.LLM.configured?() do
      %{assignment_id: socket.assigns.assignment.id, candidate_id: String.to_integer(id)}
      |> Kriterion.Workers.CandidateAnalyzeWorker.new()
      |> Oban.insert()

      Candidates.update_candidate(candidate, %{status: "analyzing"})
      candidates = Candidates.list_candidates(socket.assigns.assignment.id)

      {:noreply,
       socket
       |> assign(:candidates, candidates)
       |> put_flash(:info, "Analysis started for #{candidate.display_name}")}
    else
      {:noreply, put_flash(socket, :error, "LLM not configured. Set OPENAI_API_KEY environment variable.")}
    end
  end

  def handle_event("delete_candidate", %{"id" => id}, socket) do
    candidate = Candidates.get_candidate!(id)

    case Candidates.delete_candidate(candidate) do
      {:ok, _} ->
        candidates = Candidates.list_candidates(socket.assigns.assignment.id)

        {:noreply,
         socket
         |> assign(:candidates, candidates)
         |> put_flash(:info, "Candidate deleted successfully")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Could not delete candidate")}
    end
  end

  defp tab_class(active_tab, tab) do
    base = "px-4 py-3 text-sm font-medium border-b-2 transition-colors"

    if active_tab == tab do
      "#{base} border-blue-600 text-blue-600"
    else
      "#{base} border-transparent text-slate-600 hover:text-slate-900 hover:border-slate-300"
    end
  end

  defp status_badge_color("active"), do: "bg-emerald-50 text-emerald-700 border border-emerald-200"
  defp status_badge_color("draft"), do: "bg-amber-50 text-amber-700 border border-amber-200"
  defp status_badge_color("closed"), do: "bg-slate-100 text-slate-700 border border-slate-200"
  defp status_badge_color(_), do: "bg-slate-100 text-slate-700 border border-slate-200"

  defp candidate_status_color("pending"), do: "bg-slate-100 text-slate-700"
  defp candidate_status_color("analyzing"), do: "bg-blue-100 text-blue-700"
  defp candidate_status_color("analyzed"), do: "bg-emerald-100 text-emerald-700"
  defp candidate_status_color("rejected"), do: "bg-red-100 text-red-700"
  defp candidate_status_color(_), do: "bg-slate-100 text-slate-700"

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
