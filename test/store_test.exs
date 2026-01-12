defmodule KvStore.StoreTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  describe "property: put/get round-trip" do
    property "any key-value pair can be stored and retrieved" do
      check all(
              key <- term(),
              value <- term()
            ) do
        {:ok, store} = KvStore.new()
        :ok = KvStore.put(store, key, value)
        assert {:ok, ^value} = KvStore.get(store, key)
      end
    end
  end

  describe "property: store isolation" do
    property "operations on one store don't affect another" do
      check all(
              key <- term(),
              value_a <- term(),
              value_b <- term()
            ) do
        {:ok, store_a} = KvStore.new()
        {:ok, store_b} = KvStore.new()

        :ok = KvStore.put(store_a, key, value_a)
        :ok = KvStore.put(store_b, key, value_b)

        assert {:ok, ^value_a} = KvStore.get(store_a, key)
        assert {:ok, ^value_b} = KvStore.get(store_b, key)
      end
    end
  end

  describe "property: key isolation" do
    property "operations on key A don't affect key B" do
      check all(
              index <- integer(0..999),
              value_a <- term(),
              value_b <- term()
            ) do
        {:ok, store} = KvStore.new()

        key_a = {:key, index}
        key_b = {:key, index + 1000}

        :ok = KvStore.put(store, key_a, value_a)
        :ok = KvStore.put(store, key_b, value_b)

        :ok = KvStore.delete(store, key_a)

        assert :error = KvStore.get(store, key_a)
        assert {:ok, ^value_b} = KvStore.get(store, key_b)
      end
    end
  end

  describe "concurrency" do
    test "concurrent writes don't corrupt data (FR-011)" do
      {:ok, store} = KvStore.new()

      tasks =
        for i <- 1..100 do
          Task.async(fn ->
            :ok = KvStore.put(store, i, i * 2)
          end)
        end

      Task.await_many(tasks)

      for i <- 1..100 do
        assert {:ok, value} = KvStore.get(store, i)
        assert value == i * 2
      end
    end

    test "last write wins for concurrent writes to same key (FR-012)" do
      {:ok, store} = KvStore.new()

      tasks =
        for i <- 1..50 do
          Task.async(fn ->
            :ok = KvStore.put(store, :shared_key, i)
          end)
        end

      Task.await_many(tasks)

      assert {:ok, value} = KvStore.get(store, :shared_key)
      assert is_integer(value)
      assert value >= 1 and value <= 50
    end
  end
end
