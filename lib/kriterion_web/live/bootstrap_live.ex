defmodule KriterionWeb.BootstrapLive do
  @moduledoc """
  LiveView for initial system bootstrap and master password setup.

  This view handles the first-run experience where users create
  their master password. It provides real-time password strength
  feedback and validation before allowing setup completion.
  """
  use KriterionWeb, :live_view

  @doc """
  Initializes the bootstrap view with empty form state.
  """
  def mount(_params, _session, socket) do
    {:ok, assign(socket, form: to_form(%{}), password_strength: nil, error: nil)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-slate-50 via-blue-50 to-slate-100">
      <div class="w-full max-w-md mx-4">
        <div class="text-center mb-8">
          <div class="inline-flex items-center justify-center w-16 h-16 bg-blue-600 rounded-2xl mb-4">
            <.icon name="hero-shield-check" class="w-10 h-10 text-white" />
          </div>
          <h1 class="text-3xl font-bold text-slate-900 tracking-tight mb-2">
            Kriterion
          </h1>
          <p class="text-sm text-slate-600">
            Secure Evaluation Platform
          </p>
        </div>

        <div class="bg-white rounded-lg shadow-xl border border-slate-200 p-8">
          <div class="mb-6">
            <div class="inline-flex items-center gap-2 px-3 py-1.5 bg-amber-50 border border-amber-200 rounded-full mb-4">
              <.icon name="hero-exclamation-triangle" class="w-4 h-4 text-amber-600" />
              <span class="text-xs font-medium text-amber-900">Initial Setup Required</span>
            </div>
            <h2 class="text-xl font-semibold text-slate-900 mb-2">
              Welcome to Kriterion
            </h2>
            <p class="text-sm text-slate-600 leading-relaxed">
              Create your master password to secure encrypted artifacts and analysis data. This password will be required to unlock the application.
            </p>
          </div>

          <.form for={@form} phx-submit="setup" phx-change="validate" class="space-y-4">
            <div>
              <label for="master_password" class="block text-xs font-medium text-slate-700 uppercase tracking-wide mb-1.5">
                Master Password
              </label>
              <input
                type="password"
                name="master_password"
                id="master_password"
                required
                value={@form[:master_password].value}
                class="w-full px-4 py-2.5 border-2 border-slate-300 rounded-md focus:border-blue-500 focus:ring-0 transition-colors text-sm"
                placeholder="Enter a strong password"
              />
            </div>

            <div>
              <label for="confirm_password" class="block text-xs font-medium text-slate-700 uppercase tracking-wide mb-1.5">
                Confirm Password
              </label>
              <input
                type="password"
                name="confirm_password"
                id="confirm_password"
                required
                value={@form[:confirm_password].value}
                class="w-full px-4 py-2.5 border-2 border-slate-300 rounded-md focus:border-blue-500 focus:ring-0 transition-colors text-sm"
                placeholder="Confirm your password"
              />
            </div>

            <%= if @password_strength do %>
              <div class="pt-2">
                <div class="flex items-center gap-2 mb-2">
                  <div class="flex-1 h-2 bg-slate-200 rounded-full overflow-hidden">
                    <div class={"h-full rounded-full #{strength_color(@password_strength)}"} style={"width: #{@password_strength}%"}></div>
                  </div>
                  <span class={"text-xs font-medium #{strength_text_color(@password_strength)}"}>
                    {strength_label(@password_strength)}
                  </span>
                </div>
              </div>
            <% end %>

            <%= if @error do %>
              <div class="flex items-start gap-2 p-3 bg-red-50 border border-red-200 rounded-md">
                <.icon name="hero-x-circle" class="w-5 h-5 text-red-600 flex-shrink-0" />
                <p class="text-sm text-red-800">{@error}</p>
              </div>
            <% end %>

            <button
              type="submit"
              class="w-full bg-blue-600 hover:bg-blue-700 text-white font-medium py-2.5 px-4 rounded-md transition-colors focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
            >
              Complete Setup
            </button>
          </.form>

          <div class="mt-6 pt-6 border-t border-slate-200">
            <div class="flex items-start gap-2 text-xs text-slate-600">
              <.icon name="hero-information-circle" class="w-4 h-4 text-slate-400 mt-0.5 flex-shrink-0" />
              <p class="leading-relaxed">
                Your master password cannot be recovered. Store it securely in a password manager.
              </p>
            </div>
          </div>
        </div>

        <div class="mt-6 text-center text-xs text-slate-500">
          <p>Kriterion v0.1.0 • Secure by Design</p>
        </div>
      </div>
    </div>
    """
  end

  @doc """
  Handles form validation and updates password strength indicator.
  """
  def handle_event("validate", params, socket) do
    password = params["master_password"] || ""
    strength = calculate_password_strength(password)
    {:noreply, assign(socket, password_strength: strength, error: nil)}
  end

  @doc """
  Handles setup form submission with password validation.
  """
  def handle_event("setup", params, socket) do
    master_password = params["master_password"]
    confirm_password = params["confirm_password"]

    cond do
      master_password != confirm_password ->
        {:noreply, assign(socket, error: "Passwords do not match")}

      String.length(master_password) < 12 ->
        {:noreply, assign(socket, error: "Password must be at least 12 characters")}

      true ->
        case Kriterion.Security.bootstrap(%{password: master_password}) do
          {:ok, _} ->
            {:noreply, push_navigate(socket, to: ~p"/")}

          {:error, reason} ->
            {:noreply, assign(socket, error: "Setup failed: #{reason}")}
        end
    end
  end

  defp calculate_password_strength(password) do
    length = String.length(password)

    cond do
      length < 8 -> 20
      length < 12 -> 40
      length < 16 -> 60
      length < 20 -> 80
      true -> 100
    end
  end

  defp strength_color(strength) when strength < 40, do: "bg-red-500"
  defp strength_color(strength) when strength < 60, do: "bg-amber-500"
  defp strength_color(strength) when strength < 80, do: "bg-blue-500"
  defp strength_color(_), do: "bg-emerald-500"

  defp strength_text_color(strength) when strength < 40, do: "text-red-600"
  defp strength_text_color(strength) when strength < 60, do: "text-amber-600"
  defp strength_text_color(strength) when strength < 80, do: "text-blue-600"
  defp strength_text_color(_), do: "text-emerald-600"

  defp strength_label(strength) when strength < 40, do: "Weak"
  defp strength_label(strength) when strength < 60, do: "Fair"
  defp strength_label(strength) when strength < 80, do: "Good"
  defp strength_label(_), do: "Strong"
end
