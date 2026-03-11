defmodule KriterionWeb.CandidateLive.Show do
  @moduledoc """
  LiveView for viewing candidate details and assessment.
  """
  use KriterionWeb, :live_view

  alias Kriterion.Candidates
  alias Kriterion.Analysis
  alias Kriterion.Artifacts

  def mount(%{"assignment_id" => _assignment_id, "id" => id}, _session, socket) do
    candidate = Candidates.get_candidate_with_assignment!(id)
    assessment = Analysis.get_candidate_assessment(candidate.id)
    artifacts = Candidates.list_candidate_artifacts(candidate.id)

    {:ok,
     socket
     |> assign(:candidate, candidate)
     |> assign(:assignment, candidate.assignment)
     |> assign(:assessment, assessment)
     |> assign(:artifacts, artifacts)
     |> assign(:current_user, socket.assigns.current_scope.user)
     |> assign(:page_title, candidate.display_name)
     |> assign(:active_tab, "details")
     |> allow_upload(:candidate_files,
       accept: ~w(.pdf .doc .docx .txt .md),
       max_entries: 5,
       max_file_size: 10_000_000
     )}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <Layouts.app flash={@flash} current_scope={@current_scope}>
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

          <div class="bg-white rounded-lg border border-slate-200 shadow-sm overflow-hidden">
            <div class="p-6 border-b border-slate-200">
              <div class="flex items-start justify-between">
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
            </div>

            <div class="border-b border-slate-200">
              <nav class="flex -mb-px">
                <button
                  phx-click="switch-tab"
                  phx-value-tab="details"
                  class={[
                    "px-6 py-3 text-sm font-medium border-b-2 transition-colors",
                    if(@active_tab == "details",
                      do: "border-blue-600 text-blue-600",
                      else: "border-transparent text-slate-600 hover:text-slate-900 hover:border-slate-300"
                    )
                  ]}
                >
                  Details
                </button>
                <button
                  phx-click="switch-tab"
                  phx-value-tab="artifacts"
                  class={[
                    "px-6 py-3 text-sm font-medium border-b-2 transition-colors",
                    if(@active_tab == "artifacts",
                      do: "border-blue-600 text-blue-600",
                      else: "border-transparent text-slate-600 hover:text-slate-900 hover:border-slate-300"
                    )
                  ]}
                >
                  Documents {if length(@artifacts) > 0, do: "(#{length(@artifacts)})"}
                </button>
                <button
                  phx-click="switch-tab"
                  phx-value-tab="assessment"
                  class={[
                    "px-6 py-3 text-sm font-medium border-b-2 transition-colors",
                    if(@active_tab == "assessment",
                      do: "border-blue-600 text-blue-600",
                      else: "border-transparent text-slate-600 hover:text-slate-900 hover:border-slate-300"
                    )
                  ]}
                >
                  Assessment
                </button>
              </nav>
            </div>

            <div class="p-6">
              <%= case @active_tab do %>
                <% "details" -> %>
                  <%= if @candidate.external_reference do %>
                    <div class="mb-4">
                      <span class="text-sm font-medium text-slate-700">Reference:</span>
                      <span class="text-sm text-slate-600 ml-2">{@candidate.external_reference}</span>
                    </div>
                  <% end %>

                  <%= if @candidate.notes do %>
                    <div>
                      <h3 class="text-sm font-medium text-slate-900 uppercase tracking-wide mb-2">
                        Notes
                      </h3>
                      <p class="text-slate-700 whitespace-pre-wrap">{@candidate.notes}</p>
                    </div>
                  <% else %>
                    <p class="text-slate-500 text-sm">No additional details provided.</p>
                  <% end %>

                <% "artifacts" -> %>
                  <div class="space-y-6">
                    <div>
                      <h3 class="text-lg font-semibold text-slate-900 mb-4">
                        Upload Documents
                      </h3>
                      
                      <form phx-submit="save-artifacts" phx-change="validate-artifacts">
                        <div class="border-2 border-dashed border-slate-300 rounded-lg p-6 text-center hover:border-blue-400 transition-colors">
                          <.live_file_input upload={@uploads.candidate_files} class="hidden" id="candidate-file-input" />
                          <label for="candidate-file-input" class="cursor-pointer">
                            <.icon name="hero-document-arrow-up" class="w-12 h-12 mx-auto text-slate-400 mb-3" />
                            <p class="text-sm font-medium text-slate-900 mb-1">
                              Click to upload or drag and drop
                            </p>
                            <p class="text-xs text-slate-500">
                              Resume, portfolio, cover letter, etc. (PDF, DOC, DOCX, TXT, MD)
                            </p>
                            <p class="text-xs text-slate-500 mt-1">
                              Max 10 MB per file
                            </p>
                          </label>
                        </div>

                        <%= for entry <- @uploads.candidate_files.entries do %>
                          <div class="mt-3 flex items-center justify-between bg-slate-50 rounded-lg px-4 py-3">
                            <div class="flex items-center gap-3 min-w-0 flex-1">
                              <.icon name="hero-document" class="w-5 h-5 text-slate-400 flex-shrink-0" />
                              <span class="text-sm text-slate-700 truncate">{entry.client_name}</span>
                            </div>
                            <button
                              type="button"
                              phx-click="cancel-upload"
                              phx-value-ref={entry.ref}
                              class="ml-4 text-slate-400 hover:text-red-600"
                            >
                              <.icon name="hero-x-mark" class="w-5 h-5" />
                            </button>
                          </div>
                        <% end %>

                        <%= if length(@uploads.candidate_files.entries) > 0 do %>
                          <div class="mt-4 flex gap-2">
                            <label class="flex items-center gap-2">
                              <span class="text-sm font-medium text-slate-700">Document type:</span>
                              <select name="artifact_role" class="text-sm border-slate-300 rounded-md">
                                <option value="resume">Resume</option>
                                <option value="portfolio">Portfolio</option>
                                <option value="cover_letter">Cover Letter</option>
                                <option value="other">Other</option>
                              </select>
                            </label>
                            <button
                              type="submit"
                              class="ml-auto px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium rounded-md transition-colors"
                            >
                              Upload Files
                            </button>
                          </div>
                        <% end %>
                      </form>
                    </div>

                    <%= if length(@artifacts) > 0 do %>
                      <div>
                        <h3 class="text-lg font-semibold text-slate-900 mb-4">
                          Uploaded Documents
                        </h3>
                        <div class="space-y-2">
                          <%= for {ca_artifact, idx} <- Enum.with_index(@artifacts) do %>
                            <div class="flex items-center justify-between bg-white border border-slate-200 rounded-lg px-4 py-3 hover:border-slate-300 transition-colors">
                              <div class="flex items-center gap-3 min-w-0 flex-1">
                                <.icon name="hero-document" class="w-5 h-5 text-blue-600 flex-shrink-0" />
                                <div class="min-w-0 flex-1">
                                  <p class="text-sm font-medium text-slate-900 truncate">
                                    {ca_artifact.artifact.original_filename}
                                  </p>
                                  <p class="text-xs text-slate-500">
                                    {if ca_artifact.artifact_role, do: String.capitalize(ca_artifact.artifact_role), else: "Document"} · 
                                    {format_file_size(ca_artifact.artifact.file_size)} ·
                                    {format_date(ca_artifact.inserted_at)}
                                  </p>
                                </div>
                              </div>
                              <button
                                phx-click="delete-artifact"
                                phx-value-artifact-id={ca_artifact.artifact_id}
                                data-confirm="Are you sure you want to remove this document?"
                                class="ml-4 text-slate-400 hover:text-red-600 transition-colors"
                              >
                                <.icon name="hero-trash" class="w-5 h-5" />
                              </button>
                            </div>
                          <% end %>
                        </div>
                      </div>
                    <% else %>
                      <div class="text-center py-8">
                        <.icon name="hero-document" class="w-12 h-12 mx-auto text-slate-300 mb-3" />
                        <p class="text-sm text-slate-500">No documents uploaded yet</p>
                      </div>
                    <% end %>
                  </div>

                <% "assessment" -> %>
                  <%= if @assessment do %>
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
                  <% else %>
                    <div class="text-center py-8">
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
              <% end %>
            </div>
          </div>
        </main>
      </Layouts.app>
    </div>
    """
  end

  def handle_event("switch-tab", %{"tab" => tab}, socket) do
    {:noreply, assign(socket, :active_tab, tab)}
  end

  def handle_event("validate-artifacts", _params, socket) do
    {:noreply, socket}
  end

  def handle_event("cancel-upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :candidate_files, ref)}
  end

  def handle_event("save-artifacts", %{"artifact_role" => artifact_role}, socket) do
    uploaded_files =
      consume_uploaded_entries(socket, :candidate_files, fn %{path: path}, entry ->
        {:ok, artifact} =
          Artifacts.create_artifact(%{
            path: path,
            filename: entry.client_name,
            kind: "candidate_document"
          })

        {:ok, _} = Candidates.add_artifact_to_candidate(
          socket.assigns.candidate.id,
          artifact.id,
          artifact_role
        )

        {:ok, artifact}
      end)

    case uploaded_files do
      [_ | _] ->
        artifacts = Candidates.list_candidate_artifacts(socket.assigns.candidate.id)
        
        {:noreply,
         socket
         |> assign(:artifacts, artifacts)
         |> put_flash(:info, "#{length(uploaded_files)} document(s) uploaded successfully")
         |> assign(:active_tab, "artifacts")}

      [] ->
        {:noreply, put_flash(socket, :error, "No files were uploaded")}
    end
  end

  def handle_event("delete-artifact", %{"artifact-id" => artifact_id}, socket) do
    artifact_id = String.to_integer(artifact_id)
    
    case Candidates.remove_artifact_from_candidate(socket.assigns.candidate.id, artifact_id) do
      {:ok, _} ->
        artifacts = Candidates.list_candidate_artifacts(socket.assigns.candidate.id)
        
        {:noreply,
         socket
         |> assign(:artifacts, artifacts)
         |> put_flash(:info, "Document removed successfully")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Failed to remove document")}
    end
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

  defp format_file_size(bytes) when bytes < 1024, do: "#{bytes} B"
  defp format_file_size(bytes) when bytes < 1024 * 1024, do: "#{Float.round(bytes / 1024, 1)} KB"
  defp format_file_size(bytes), do: "#{Float.round(bytes / (1024 * 1024), 1)} MB"

  defp format_date(datetime) do
    Calendar.strftime(datetime, "%b %d, %Y")
  end
end
