defmodule KvStoreTest do
  use ExUnit.Case, async: false

  setup do
    KvStore.clear()
    :ok
  end

  test "put and get a value" do
    assert :ok = KvStore.put(:name, "alice")
    assert {:ok, "alice"} = KvStore.get(:name)
  end

  test "get returns :error for missing key" do
    assert :error = KvStore.get(:missing)
  end

  test "get with default returns default for missing key" do
    assert "fallback" = KvStore.get(:missing, "fallback")
  end

  test "get with default returns value when key exists" do
    KvStore.put(:key, "val")
    assert "val" = KvStore.get(:key, "fallback")
  end

  test "delete removes a key" do
    KvStore.put(:key, "val")
    assert :ok = KvStore.delete(:key)
    assert :error = KvStore.get(:key)
  end

  test "delete on missing key is a no-op" do
    assert :ok = KvStore.delete(:nonexistent)
  end

  test "keys returns all stored keys" do
    KvStore.put(:a, 1)
    KvStore.put(:b, 2)
    assert Enum.sort(KvStore.keys()) == [:a, :b]
  end

  test "clear removes all entries" do
    KvStore.put(:a, 1)
    KvStore.put(:b, 2)
    assert :ok = KvStore.clear()
    assert KvStore.size() == 0
  end

  test "size returns entry count" do
    assert KvStore.size() == 0
    KvStore.put(:x, 1)
    assert KvStore.size() == 1
  end

  test "put overwrites existing value" do
    KvStore.put(:key, "old")
    KvStore.put(:key, "new")
    assert {:ok, "new"} = KvStore.get(:key)
  end

  test "supports various key and value types" do
    KvStore.put("string_key", %{nested: true})
    KvStore.put({:tuple, 1}, [1, 2, 3])
    KvStore.put(42, :atom_val)

    assert {:ok, %{nested: true}} = KvStore.get("string_key")
    assert {:ok, [1, 2, 3]} = KvStore.get({:tuple, 1})
    assert {:ok, :atom_val} = KvStore.get(42)
  end
end
