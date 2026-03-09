defmodule Kriterion.Repo do
  use Ecto.Repo,
    otp_app: :kriterion,
    adapter: Ecto.Adapters.Postgres
end
