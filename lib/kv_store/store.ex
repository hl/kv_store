defmodule KvStore.Store do
  @moduledoc false
  use GenServer

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, :ok, opts)
  end

  @impl true
  def init(:ok) do
    {:ok, %{}}
  end

  @impl true
  def handle_call({:put, key, value}, _from, state) do
    {:reply, :ok, Map.put(state, key, value)}
  end

  @impl true
  def handle_call({:get, key}, _from, state) do
    result = Map.fetch(state, key)
    {:reply, result, state}
  end

  @impl true
  def handle_call({:delete, key}, _from, state) do
    {:reply, :ok, Map.delete(state, key)}
  end

  @impl true
  def handle_call(:keys, _from, state) do
    {:reply, {:ok, Map.keys(state)}, state}
  end

  @impl true
  def handle_call({:has_key, key}, _from, state) do
    {:reply, Map.has_key?(state, key), state}
  end
end
