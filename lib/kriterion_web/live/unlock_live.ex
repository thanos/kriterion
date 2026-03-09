defmodule KriterionWeb.UnlockLive do
  @moduledoc """
  LiveView for application unlock screen.

  Displays a secure login interface where users must enter their
  master password to unlock the application and access protected resources.
  """
  use KriterionWeb, :live_view

  @doc """
  Initializes the unlock view with empty form state.
  """
  def mount(_params, _session, socket) do
    {:ok, assign(socket, form: to_form(%{}), error: nil, show_password: false)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-slate-100 via-slate-50 to-slate-100">
      <div class="w-full max-w-sm mx-4">
        <div class="text-center mb-8">
          <div class="inline-flex items-center justify-center w-20 h-20 bg-red-600 rounded-2xl mb-6 shadow-lg">
            <.icon name="hero-lock-closed" class="w-12 h-12 text-white" />
          </div>
          <h1 class="text-2xl font-bold text-slate-900 tracking-tight mb-2">
            Kriterion is Locked
          </h1>
          <p class="text-sm text-slate-600">
            Enter your master password to continue
          </p>
        </div>

        <div class="bg-white rounded-lg shadow-xl border border-slate-200 p-8">
          <.form for={@form} phx-submit="unlock" class="space-y-4">
            <div>
              <label for="password" class="block text-xs font-medium text-slate-700 uppercase tracking-wide mb-1.5">
                Master Password
              </label>
              <div class="relative">
                <input
                  type={if @show_password, do: "text", else: "password"}
                  name="password"
                  id="password"
                  required
                  autofocus
                  class="w-full px-4 py-2.5 pr-10 border-2 border-slate-300 rounded-md focus:border-blue-500 focus:ring-0 transition-colors text-sm"
                  placeholder="Enter your password"
                />
                <button
                  type="button"
                  phx-click="toggle_password"
                  class="absolute right-2 top-1/2 -translate-y-1/2 p-1.5 hover:bg-slate-100 rounded-md transition-colors"
                >
                  <%= if @show_password do %>
                    <.icon name="hero-eye-slash" class="w-4 h-4 text-slate-600" />
                  <% else %>
                    <.icon name="hero-eye" class="w-4 h-4 text-slate-600" />
                  <% end %>
                </button>
              </div>
            </div>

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
              Unlock
            </button>
          </.form>

          <div class="mt-6 pt-6 border-t border-slate-200">
            <div class="flex items-start gap-2 text-xs text-slate-600">
              <.icon name="hero-information-circle" class="w-4 h-4 text-slate-400 mt-0.5 flex-shrink-0" />
              <p class="leading-relaxed">
                Your data is encrypted and protected. Without the correct password, access is impossible.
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
  Toggles password visibility between hidden and visible states.
  """
  def handle_event("toggle_password", _, socket) do
    {:noreply, assign(socket, show_password: !socket.assigns.show_password)}
  end

  @doc """
  Handles unlock form submission and password verification.
  """
  def handle_event("unlock", %{"password" => password}, socket) do
    case Kriterion.Security.unlock(password) do
      {:ok, _} ->
        {:noreply, push_navigate(socket, to: ~p"/")}

      {:error, _} ->
        {:noreply, assign(socket, error: "Incorrect password. Please try again.")}
    end
  end
end
