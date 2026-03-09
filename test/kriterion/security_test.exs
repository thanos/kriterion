defmodule Kriterion.SecurityTest do
  use ExUnit.Case, async: true

  alias Kriterion.Security

  doctest Kriterion.Security

  describe "bootstrapped?/0" do
    test "returns false by default" do
      assert Security.bootstrapped?() == false
    end
  end

  describe "unlocked?/0" do
    test "returns false by default" do
      assert Security.unlocked?() == false
    end
  end

  describe "bootstrap/1" do
    test "returns {:ok, :bootstrapped} with valid params" do
      params = %{password: "securepassword123"}
      assert {:ok, :bootstrapped} = Security.bootstrap(params)
    end

    test "returns {:ok, :bootstrapped} with empty params (placeholder)" do
      assert {:ok, :bootstrapped} = Security.bootstrap(%{})
    end
  end

  describe "unlock/1" do
    test "returns {:ok, :unlocked} with any password (placeholder)" do
      assert {:ok, :unlocked} = Security.unlock("anypassword")
    end

    test "returns {:ok, :unlocked} with empty string (placeholder)" do
      assert {:ok, :unlocked} = Security.unlock("")
    end
  end

  describe "lock/0" do
    test "returns {:ok, :locked}" do
      assert {:ok, :locked} = Security.lock()
    end
  end
end
