defmodule KvStore do
  @moduledoc """
  An in-memory key-value store library for Elixir.

  Provides a simple interface for storing, retrieving, and managing key-value pairs
  using isolated store instances. Each store is backed by a GenServer process.

  ## Features

  - Store any Erlang term as keys or values
  - Multiple isolated store instances
  - Concurrent access with last-write-wins semantics
  - Clear distinction between "not found" and stored nil values

  ## Example

      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :name, "Alice")
      {:ok, "Alice"} = KvStore.get(store, :name)
      :ok = KvStore.destroy(store)

  """

  @type store :: pid()
  @type key :: any()
  @type value :: any()

  @doc """
  Creates a new, empty store instance.

  Returns `{:ok, pid}` where pid identifies the new store.
  Each call creates an independent, isolated store.

  ## Examples

      {:ok, store} = KvStore.new()

  """
  @spec new() :: {:ok, store()} | {:error, term()}
  def new do
    KvStore.Store.start_link()
  end

  @doc """
  Destroys a store, releasing its resources.

  All data in the store is lost. Subsequent operations on the store
  return `{:error, :store_destroyed}`.

  ## Examples

      {:ok, store} = KvStore.new()
      :ok = KvStore.destroy(store)

  """
  @spec destroy(store()) :: :ok | {:error, :store_destroyed}
  def destroy(store) do
    GenServer.stop(store, :normal)
    :ok
  catch
    :exit, {:noproc, _} -> {:error, :store_destroyed}
  end

  @doc """
  Stores a value associated with a key.

  Stores the value, replacing any existing value for the key.
  Accepts any term as key or value, including nil.

  ## Examples

      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :count, 1)
      :ok = KvStore.put(store, :count, 2)  # Replaces previous value

  """
  @spec put(store(), key(), value()) :: :ok | {:error, :store_destroyed | :out_of_memory}
  def put(store, key, value) do
    GenServer.call(store, {:put, key, value})
  catch
    :exit, {:noproc, _} -> {:error, :store_destroyed}
  end

  @doc """
  Retrieves the value associated with a key.

  Returns `{:ok, value}` if key exists, `:error` if key does not exist.
  This allows distinguishing between stored nil values and missing keys.

  ## Examples

      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :name, "Alice")
      {:ok, "Alice"} = KvStore.get(store, :name)
      :error = KvStore.get(store, :missing)

  """
  @spec get(store(), key()) :: {:ok, value()} | :error | {:error, :store_destroyed}
  def get(store, key) do
    GenServer.call(store, {:get, key})
  catch
    :exit, {:noproc, _} -> {:error, :store_destroyed}
  end

  @doc """
  Removes a key and its associated value from the store.

  Succeeds silently if key does not exist (idempotent).

  ## Examples

      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :temp, "data")
      :ok = KvStore.delete(store, :temp)
      :ok = KvStore.delete(store, :nonexistent)  # No error

  """
  @spec delete(store(), key()) :: :ok | {:error, :store_destroyed}
  def delete(store, key) do
    GenServer.call(store, {:delete, key})
  catch
    :exit, {:noproc, _} -> {:error, :store_destroyed}
  end

  @doc """
  Returns all keys currently in the store.

  Order is not guaranteed and may vary between calls.
  Returns `{:ok, []}` for empty store.

  ## Examples

      {:ok, store} = KvStore.new()
      {:ok, []} = KvStore.keys(store)
      :ok = KvStore.put(store, :a, 1)
      :ok = KvStore.put(store, :b, 2)
      {:ok, keys} = KvStore.keys(store)
      # keys contains :a and :b (order not guaranteed)

  """
  @spec keys(store()) :: {:ok, [key()]} | {:error, :store_destroyed}
  def keys(store) do
    GenServer.call(store, :keys)
  catch
    :exit, {:noproc, _} -> {:error, :store_destroyed}
  end

  @doc """
  Checks if a key exists in the store.

  Returns `true` if key exists (even if value is nil).
  Returns `false` if key does not exist.

  ## Examples

      {:ok, store} = KvStore.new()
      :ok = KvStore.put(store, :present, nil)
      true = KvStore.has_key?(store, :present)
      false = KvStore.has_key?(store, :absent)

  """
  @spec has_key?(store(), key()) :: boolean() | {:error, :store_destroyed}
  def has_key?(store, key) do
    GenServer.call(store, {:has_key, key})
  catch
    :exit, {:noproc, _} -> {:error, :store_destroyed}
  end
end
