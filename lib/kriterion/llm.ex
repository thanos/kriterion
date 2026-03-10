defmodule Kriterion.LLM do
  @moduledoc """
  LLM provider abstraction layer using the openai library.

  Provides a simple interface for chat completions with support for
  OpenAI and OpenAI-compatible APIs.
  """

  @doc """
  Sends a chat completion request to the configured provider.

  ## Options
    * `:model` - The model to use (default: "gpt-4o-mini")
    * `:temperature` - Response randomness (default: 0.3)
    * `:max_tokens` - Maximum tokens in response (default: 2000)

  ## Examples

      iex> Kriterion.LLM.chat([%{role: "user", content: "Hello"}])
      {:ok, "Hello! How can I help you?"}

  """
  @spec chat(list(map()), keyword()) :: {:ok, String.t()} | {:error, term()}
  def chat(messages, opts \\ []) do
    model = Keyword.get(opts, :model, default_model())
    temperature = Keyword.get(opts, :temperature, 0.3)
    max_tokens = Keyword.get(opts, :max_tokens, 2000)

    config = get_config()

    request = %{
      model: model,
      messages: messages,
      temperature: temperature,
      max_tokens: max_tokens
    }

    case OpenAI.chat_completion(request, config) do
      {:ok, %{choices: [%{"message" => %{"content" => content}} | _]}} ->
        {:ok, content}

      {:ok, response} ->
        {:error, {:unexpected_response, response}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  @doc """
  Sends a chat completion request expecting JSON response.
  """
  @spec chat_json(list(map()), keyword()) :: {:ok, map()} | {:error, term()}
  def chat_json(messages, opts \\ []) do
    case chat(messages, opts) do
      {:ok, content} ->
        parse_json_response(content)

      error ->
        error
    end
  end

  @doc """
  Returns true if the LLM is configured and available.
  """
  @spec configured?() :: boolean()
  def configured? do
    config = Application.get_env(:kriterion, :llm, %{})
    Map.has_key?(config, :api_key) and config.api_key not in [nil, ""]
  end

  @doc """
  Returns the current provider configuration.
  """
  @spec get_provider_info() :: map()
  def get_provider_info do
    config = Application.get_env(:kriterion, :llm, %{})

    %{
      provider: Map.get(config, :provider, "openai"),
      model: Map.get(config, :model, default_model()),
      configured: configured?()
    }
  end

  defp get_config do
    app_config = Application.get_env(:kriterion, :llm, %{})

    base_config = %OpenAI.Config{
      api_key: Map.get(app_config, :api_key, System.get_env("OPENAI_API_KEY")),
      http_options: [recv_timeout: 60_000]
    }

    case Map.get(app_config, :api_base) do
      nil -> base_config
      base_url -> %{base_config | api_url: base_url}
    end
  end

  defp default_model do
    config = Application.get_env(:kriterion, :llm, %{})
    Map.get(config, :model, "gpt-4o-mini")
  end

  defp parse_json_response(content) do
    content
    |> String.trim()
    |> extract_json()
    |> Jason.decode()
    |> case do
      {:ok, parsed} -> {:ok, parsed}
      {:error, _} -> {:error, :invalid_json}
    end
  end

  defp extract_json(content) do
    case Regex.run(~r/```json\s*([\s\S]*?)\s*```/, content) do
      [_, json] -> json
      nil -> content
    end
  end
end
