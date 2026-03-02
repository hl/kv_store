defmodule KvStore.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      KvStore.Server
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: KvStore.Supervisor)
  end
end
