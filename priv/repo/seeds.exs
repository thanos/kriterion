# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs

alias Kriterion.{Repo, Accounts}
alias Kriterion.Accounts.User

# Create admin user if not exists
case Repo.get_by(User, email: "admin@example.com") do
  nil ->
    IO.puts("Creating admin user...")
    
    # Create user with email AND password
    changeset = 
      %User{}
      |> User.email_changeset(%{email: "admin@example.com"})
      |> User.password_changeset(%{password: "AdminPassword123!"})
      |> User.confirm_changeset()
      |> Ecto.Changeset.change(%{
        role: "admin",
        full_name: "System Administrator"
      })
    
    {:ok, _user} = Repo.insert(changeset)
    
    IO.puts("✅ Created admin user:")
    IO.puts("   Email: admin@example.com")
    IO.puts("   Password: AdminPassword123!")
    IO.puts("   Role: admin")
    IO.puts("")
    IO.puts("   You can now login at http://localhost:4000/users/log-in")
    
  user ->
    IO.puts("⚠️  Admin user already exists: #{user.email} (role: #{user.role})")
end
