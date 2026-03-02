defmodule KvStoreTest do
  use ExUnit.Case, async: true

  describe "new/0" do
    test "returns {:ok, pid} on success" do
      assert {:ok, store} = KvStore.new()
      assert is_pid(store)
    end

    test "store is usable after creation" do
      {:ok, store} = KvStore.new()
      assert Process.alive?(store)
    end
  end

  describe "put/3 and get/2" do
    test "put/get round-trip returns stored value" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :key, "value")
      assert {:ok, "value"} = KvStore.get(store, :key)
    end

    test "get on missing key returns :error" do
      {:ok, store} = KvStore.new()
      assert :error = KvStore.get(store, :missing)
    end

    test "put replaces existing value" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :key, "first")
      :ok = KvStore.put(store, :key, "second")
      assert {:ok, "second"} = KvStore.get(store, :key)
    end

    test "nil as valid key" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, nil, "nil key value")
      assert {:ok, "nil key value"} = KvStore.get(store, nil)
    end

    test "empty string as valid key" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, "", "empty string key value")
      assert {:ok, "empty string key value"} = KvStore.get(store, "")
    end

    test "nil as valid value is distinct from not found" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :key, nil)
      assert {:ok, nil} = KvStore.get(store, :key)
      assert :error = KvStore.get(store, :other_key)
    end
  end

  describe "delete/2" do
    test "delete removes key" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :key, "value")
      :ok = KvStore.delete(store, :key)
      assert :error = KvStore.get(store, :key)
    end

    test "delete on missing key succeeds silently" do
      {:ok, store} = KvStore.new()
      assert :ok = KvStore.delete(store, :nonexistent)
    end

    test "delete doesn't affect other keys" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :a, 1)
      :ok = KvStore.put(store, :b, 2)
      :ok = KvStore.delete(store, :a)
      assert :error = KvStore.get(store, :a)
      assert {:ok, 2} = KvStore.get(store, :b)
    end
  end

  describe "keys/1" do
    test "keys on empty store returns empty list" do
      {:ok, store} = KvStore.new()
      assert {:ok, []} = KvStore.keys(store)
    end

    test "keys returns all stored keys" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :a, 1)
      :ok = KvStore.put(store, :b, 2)
      :ok = KvStore.put(store, :c, 3)
      {:ok, keys} = KvStore.keys(store)
      assert length(keys) == 3
      assert :a in keys
      assert :b in keys
      assert :c in keys
    end

    test "keys excludes deleted keys" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :a, 1)
      :ok = KvStore.put(store, :b, 2)
      :ok = KvStore.delete(store, :a)
      {:ok, keys} = KvStore.keys(store)
      assert keys == [:b]
    end
  end

  describe "has_key?/2" do
    test "returns true for existing key" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :key, "value")
      assert KvStore.has_key?(store, :key) == true
    end

    test "returns false for missing key" do
      {:ok, store} = KvStore.new()
      assert KvStore.has_key?(store, :missing) == false
    end

    test "returns true when value is nil" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :key, nil)
      assert KvStore.has_key?(store, :key) == true
    end
  end

  describe "store isolation" do
    test "two stores don't share data" do
      {:ok, store_a} = KvStore.new()
      {:ok, store_b} = KvStore.new()

      :ok = KvStore.put(store_a, :key, "value A")
      :ok = KvStore.put(store_b, :key, "value B")

      assert {:ok, "value A"} = KvStore.get(store_a, :key)
      assert {:ok, "value B"} = KvStore.get(store_b, :key)
    end
  end

  describe "destroy/1" do
    test "makes store unusable" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :key, "value")
      :ok = KvStore.destroy(store)

      refute Process.alive?(store)
    end

    test "operations on destroyed store return {:error, :store_destroyed}" do
      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :key, "value")
      :ok = KvStore.destroy(store)

      assert {:error, :store_destroyed} = KvStore.get(store, :key)
      assert {:error, :store_destroyed} = KvStore.put(store, :new, "value")
      assert {:error, :store_destroyed} = KvStore.delete(store, :key)
      assert {:error, :store_destroyed} = KvStore.keys(store)
      assert {:error, :store_destroyed} = KvStore.has_key?(store, :key)
      assert {:error, :store_destroyed} = KvStore.destroy(store)
    end
  end
end
