defmodule Kriterion.Repo.Migrations.AddUserToAssignments do
  use Ecto.Migration

  def up do
    # Step 1: Add column as nullable first
    alter table(:assignments) do
      add :user_id, :bigint
    end

    flush()
    
    # Step 2: Create a default user if none exist, then update assignments
    execute """
    DO $$
    DECLARE
      default_user_id BIGINT;
    BEGIN
      SELECT id INTO default_user_id FROM users ORDER BY inserted_at ASC LIMIT 1;
      
      IF default_user_id IS NOT NULL THEN
        UPDATE assignments SET user_id = default_user_id WHERE user_id IS NULL;
      END IF;
    END $$;
    """
    
    # Step 3: Make it NOT NULL and add foreign key
    execute "ALTER TABLE assignments ALTER COLUMN user_id SET NOT NULL"
    execute "ALTER TABLE assignments ADD CONSTRAINT assignments_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT"

    create index(:assignments, [:user_id])
  end

  def down do
    drop index(:assignments, [:user_id])
    execute "ALTER TABLE assignments DROP CONSTRAINT IF EXISTS assignments_user_id_fkey"
    
    alter table(:assignments) do
      remove :user_id
    end
  end
end
