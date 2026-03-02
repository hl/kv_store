defmodule KvStore do
  @moduledoc """
  In-memory key-value store backed by ETS.

  Reads go directly to ETS (no GenServer bottleneck).
  Writes are serialized through a GenServer that owns the table.
  """

  @table __MODULE__

  def get(key) do
    case :ets.lookup(@table, key) do
      [{^key, value}] -> {:ok, value}
      [] -> :error
    end
  end

  def get(key, default) do
    case get(key) do
      {:ok, value} -> value
      :error -> default
    end
  end

  def put(key, value) do
    GenServer.call(KvStore.Server, {:put, key, value})
  end

  def delete(key) do
    GenServer.call(KvStore.Server, {:delete, key})
  end

  def keys do
    :ets.select(@table, [{{:"$1", :_}, [], [:"$1"]}])
  end

  def clear do
    GenServer.call(KvStore.Server, :clear)
  end

  def size do
    :ets.info(@table, :size)
  end
end
