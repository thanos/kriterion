defmodule Kriterion.Repo.Migrations.AddRoleAndEncryptionToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :role, :string, default: "reviewer", null: false
      add :encryption_key_wrapped, :binary
      add :full_name, :string
    end

    create index(:users, [:role])
  end
end
