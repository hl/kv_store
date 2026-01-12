# Quickstart: KvStore

Get started with the KvStore library in under 5 minutes.

## Installation

Add `kv_store` to your dependencies in `mix.exs`:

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

## Basic Usage

### Create a Store

```elixir
{:ok, store} = KvStore.new()
```

### Store and Retrieve Values

```elixir
# Store a value
:ok = KvStore.put(store, :user_name, "Alice")

# Retrieve it
{:ok, "Alice"} = KvStore.get(store, :user_name)

# Missing keys return :error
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

# All subsequent operations fail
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

### Complex Keys

```elixir
# Tuples as keys
:ok = KvStore.put(store, {:user, 42}, %{name: "Bob"})

# Maps as keys (compared by content)
:ok = KvStore.put(store, %{type: :config}, [setting: true])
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

## Concurrent Access

KvStore is safe for concurrent access. Multiple processes can read and write to the same store:

```elixir
{:ok, store} = KvStore.new()

# Spawn concurrent writers
tasks = for i <- 1..100 do
  Task.async(fn -> KvStore.put(store, i, i * 2) end)
end

Task.await_many(tasks)

# All writes succeeded
{:ok, 200} = KvStore.get(store, 100)
```

For concurrent writes to the same key, last-write-wins:

```elixir
# Both tasks write to :counter - one will "win"
Task.async(fn -> KvStore.put(store, :counter, 1) end)
Task.async(fn -> KvStore.put(store, :counter, 2) end)
# Final value will be either 1 or 2
```

## Error Handling

```elixir
{:ok, store} = KvStore.new()

case KvStore.get(store, :key) do
  {:ok, value} -> IO.puts("Found: #{inspect(value)}")
  :error -> IO.puts("Key not found")
  {:error, :store_destroyed} -> IO.puts("Store no longer exists")
end
```

## Next Steps

- See the full [API documentation](contracts/api.md) for all functions
- Review [data-model.md](data-model.md) for type specifications
- Check the [spec.md](spec.md) for complete acceptance criteria
