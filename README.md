# KvStore

An in-memory key-value store library for Elixir using GenServer for state management.

## Features

- Store any Erlang term as keys or values
- Multiple isolated store instances
- Concurrent access with last-write-wins semantics
- Clear distinction between "not found" and stored nil values

## Installation

Add `kv_store` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:kv_store, "~> 0.1.0"}
  ]
end
```

Then fetch dependencies:

```bash
mix deps.get
```

## Quickstart

### Create a Store

```elixir
{:ok, store} = KvStore.new()
```

### Store and Retrieve Values

```elixir
:ok = KvStore.put(store, :user_name, "Alice")
{:ok, "Alice"} = KvStore.get(store, :user_name)
:error = KvStore.get(store, :missing_key)
```

### Check Key Existence

```elixir
true = KvStore.has_key?(store, :user_name)
false = KvStore.has_key?(store, :unknown)
```

### List All Keys

```elixir
:ok = KvStore.put(store, :a, 1)
:ok = KvStore.put(store, :b, 2)
{:ok, keys} = KvStore.keys(store)
# keys contains :user_name, :a, :b (order not guaranteed)
```

### Delete Keys

```elixir
:ok = KvStore.delete(store, :user_name)
:error = KvStore.get(store, :user_name)
```

### Destroy the Store

```elixir
:ok = KvStore.destroy(store)
{:error, :store_destroyed} = KvStore.get(store, :a)
```

## Special Values

### Nil as Key or Value

```elixir
# nil is a valid key
:ok = KvStore.put(store, nil, "value for nil key")
{:ok, "value for nil key"} = KvStore.get(store, nil)

# nil is a valid value (distinguishable from "not found")
:ok = KvStore.put(store, :empty, nil)
{:ok, nil} = KvStore.get(store, :empty)  # Found with nil value
:error = KvStore.get(store, :nonexistent)  # Not found
```

## Multiple Stores

Stores are isolated from each other:

```elixir
{:ok, store_a} = KvStore.new()
{:ok, store_b} = KvStore.new()

:ok = KvStore.put(store_a, :key, "value A")
:ok = KvStore.put(store_b, :key, "value B")

{:ok, "value A"} = KvStore.get(store_a, :key)
{:ok, "value B"} = KvStore.get(store_b, :key)
```

## API Reference

| Function | Returns | Description |
|----------|---------|-------------|
| `new/0` | `{:ok, pid}` | Create new store |
| `destroy/1` | `:ok` | Destroy store |
| `get/2` | `{:ok, value}` / `:error` | Get value by key |
| `put/3` | `:ok` | Store key-value pair |
| `delete/2` | `:ok` | Remove key |
| `has_key?/2` | `boolean` | Check key existence |
| `keys/1` | `{:ok, [keys]}` | List all keys |

## License

MIT
