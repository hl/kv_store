# API Contract: KvStore

**Date**: 2026-01-12 | **Feature**: 001-kv-store

This document defines the public API contract for the KvStore library. All functions are in the `KvStore` module.

---

## Module: KvStore

The main public interface for the key-value store library.

### Types

```elixir
@type store :: pid()
@type key :: any()
@type value :: any()
```

---

## Lifecycle Functions

### new/0

Creates a new, empty store instance.

```elixir
@spec new() :: {:ok, store()} | {:error, term()}
```

**Behavior**:
- Returns `{:ok, pid}` where pid identifies the new store
- Each call creates an independent, isolated store
- Store starts empty (no key-value pairs)

**Errors**:
- `{:error, reason}` if process creation fails (rare, system-level issue)

**Example**:
```elixir
{:ok, store} = KvStore.new()
```

---

### destroy/1

Destroys a store, releasing its resources.

```elixir
@spec destroy(store()) :: :ok | {:error, :store_destroyed}
```

**Behavior**:
- Terminates the store process
- All data in the store is lost
- Subsequent operations on the store return `{:error, :store_destroyed}`

**Errors**:
- `{:error, :store_destroyed}` if store already destroyed

**Example**:
```elixir
{:ok, store} = KvStore.new()
:ok = KvStore.destroy(store)
```

---

## Core Operations

### get/2

Retrieves the value associated with a key.

```elixir
@spec get(store(), key()) :: {:ok, value()} | :error | {:error, :store_destroyed}
```

**Behavior**:
- Returns `{:ok, value}` if key exists
- Returns `:error` if key does not exist (distinguishable from `{:ok, nil}`)

**Errors**:
- `:error` - key not found
- `{:error, :store_destroyed}` - store has been destroyed

**Example**:
```elixir
{:ok, store} = KvStore.new()
:ok = KvStore.put(store, :name, "Alice")
{:ok, "Alice"} = KvStore.get(store, :name)
:error = KvStore.get(store, :missing)
```

---

### put/3

Stores a value associated with a key.

```elixir
@spec put(store(), key(), value()) :: :ok | {:error, :store_destroyed | :out_of_memory}
```

**Behavior**:
- Stores the value, replacing any existing value for the key
- Returns `:ok` on success
- Accepts any term as key or value, including nil

**Errors**:
- `{:error, :store_destroyed}` - store has been destroyed
- `{:error, :out_of_memory}` - system memory exhausted; store remains consistent with prior contents

**Example**:
```elixir
{:ok, store} = KvStore.new()
:ok = KvStore.put(store, :count, 1)
:ok = KvStore.put(store, :count, 2)  # Replaces previous value
:ok = KvStore.put(store, nil, "nil key")  # nil is a valid key
:ok = KvStore.put(store, :empty, nil)  # nil is a valid value
```

---

### delete/2

Removes a key and its associated value from the store.

```elixir
@spec delete(store(), key()) :: :ok | {:error, :store_destroyed}
```

**Behavior**:
- Removes the key-value pair if key exists
- Succeeds silently if key does not exist (idempotent)
- Returns `:ok` on success

**Errors**:
- `{:error, :store_destroyed}` - store has been destroyed

**Example**:
```elixir
{:ok, store} = KvStore.new()
:ok = KvStore.put(store, :temp, "data")
:ok = KvStore.delete(store, :temp)
:ok = KvStore.delete(store, :nonexistent)  # No error
```

---

## Query Operations

### has_key?/2

Checks if a key exists in the store.

```elixir
@spec has_key?(store(), key()) :: boolean() | {:error, :store_destroyed}
```

**Behavior**:
- Returns `true` if key exists (even if value is nil)
- Returns `false` if key does not exist

**Errors**:
- `{:error, :store_destroyed}` - store has been destroyed

**Example**:
```elixir
{:ok, store} = KvStore.new()
:ok = KvStore.put(store, :present, nil)
true = KvStore.has_key?(store, :present)
false = KvStore.has_key?(store, :absent)
```

---

### keys/1

Returns all keys currently in the store.

```elixir
@spec keys(store()) :: {:ok, [key()]} | {:error, :store_destroyed}
```

**Behavior**:
- Returns `{:ok, list}` containing all keys
- Order is not guaranteed and may vary between calls
- Returns `{:ok, []}` for empty store
- Returned list is a snapshot; subsequent modifications don't affect it

**Errors**:
- `{:error, :store_destroyed}` - store has been destroyed

**Example**:
```elixir
{:ok, store} = KvStore.new()
{:ok, []} = KvStore.keys(store)
:ok = KvStore.put(store, :a, 1)
:ok = KvStore.put(store, :b, 2)
{:ok, keys} = KvStore.keys(store)
true = :a in keys and :b in keys
```

---

## Function Summary

| Function | Arity | Returns | Description |
|----------|-------|---------|-------------|
| `new` | 0 | `{:ok, pid}` | Create new store |
| `destroy` | 1 | `:ok` | Destroy store |
| `get` | 2 | `{:ok, v}` / `:error` | Get value by key |
| `put` | 3 | `:ok` | Store key-value pair |
| `delete` | 2 | `:ok` | Remove key |
| `has_key?` | 2 | `boolean` | Check key existence |
| `keys` | 1 | `{:ok, [k]}` | List all keys |

---

## Error Reference

| Error | Meaning | Operations |
|-------|---------|------------|
| `:error` | Key not found | `get/2` |
| `{:error, :store_destroyed}` | Store process terminated | All operations |
| `{:error, :out_of_memory}` | System memory exhausted | `put/3` |
