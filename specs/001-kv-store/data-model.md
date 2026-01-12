# Data Model: Key-Value Store

**Date**: 2026-01-12 | **Feature**: 001-kv-store

## Entities

### Store

The primary entity - an isolated container for key-value pairs.

| Attribute | Type | Description |
|-----------|------|-------------|
| pid | `pid()` | Process identifier returned by `GenServer.start_link/3` |
| data | `map()` | Internal state: `%{key => value}` where key and value are `any()` |

**State Transitions**:
```
[not exists] --new/0--> [running] --destroy/1--> [terminated]
```

**Invariants**:
- A store is uniquely identified by its pid
- Store isolation: operations on one store never affect another
- After termination, all operations return `{:error, :store_destroyed}`

---

### Key

A value used to identify stored data.

| Constraint | Rule |
|------------|------|
| Type | Any Erlang term (`any()`) |
| Uniqueness | Unique within a single store instance |
| Comparison | Structural equality (Erlang term comparison) |
| Immutability | Key identity is fixed at storage time |

**Valid Key Examples**:
- Atoms: `:user_id`, `:config`
- Strings: `"session_123"`, `""`
- Integers: `1`, `-999`
- Nil: `nil`
- Tuples: `{:user, 42}`
- Maps: `%{name: "test"}` (compared by content, order-independent)
- Lists: `[1, 2, 3]` (compared by element order)

---

### Value

The data associated with a key.

| Constraint | Rule |
|------------|------|
| Type | Any Erlang term (`any()`) |
| Nullability | `nil` is a valid value, distinct from "not found" |

---

## Type Specifications

```elixir
@type store :: pid()
@type key :: any()
@type value :: any()

# Result types (excluding :store_destroyed which applies to all operations)
@type get_result :: {:ok, value()} | :error | {:error, :store_destroyed}
@type put_result :: :ok | {:error, :store_destroyed | :out_of_memory}
@type delete_result :: :ok | {:error, :store_destroyed}
@type keys_result :: {:ok, [key()]} | {:error, :store_destroyed}
@type exists_result :: boolean() | {:error, :store_destroyed}
@type new_result :: {:ok, store()} | {:error, term()}
@type destroy_result :: :ok | {:error, :store_destroyed}
```

---

## Relationships

```
┌─────────────────────────────────────────────┐
│                  Runtime                     │
│                                             │
│  ┌──────────┐    ┌──────────┐              │
│  │ Store A  │    │ Store B  │   ...        │
│  │ (pid_a)  │    │ (pid_b)  │              │
│  └────┬─────┘    └────┬─────┘              │
│       │               │                     │
│  ┌────▼─────┐    ┌────▼─────┐              │
│  │  Map A   │    │  Map B   │   (isolated) │
│  │ {k1: v1} │    │ {k2: v2} │              │
│  │ {k2: v3} │    │          │              │
│  └──────────┘    └──────────┘              │
└─────────────────────────────────────────────┘
```

**Cardinality**:
- One Store contains zero or more key-value pairs (1:N)
- Each key exists in at most one store (keys are not shared)
- Stores are independent (no cross-store relationships)

---

## Validation Rules

### From Spec Requirements

| Rule ID | Entity | Validation |
|---------|--------|------------|
| FR-009 | Key | Accept any data type including nil |
| FR-010 | Value | Accept any data type including nil |
| FR-003 | Get | Must distinguish "not found" from stored nil |
| FR-006 | Delete | Must not error on non-existent key |
| FR-016 | Store | Must error on operations after destroy |

### Error Conditions

| Operation | Condition | Result |
|-----------|-----------|--------|
| get | Key not found | `:error` |
| get | Store destroyed | `{:error, :store_destroyed}` |
| put | Store destroyed | `{:error, :store_destroyed}` |
| put | Memory exhausted | `{:error, :out_of_memory}` |
| delete | Store destroyed | `{:error, :store_destroyed}` |
| keys | Store destroyed | `{:error, :store_destroyed}` |
| has_key? | Store destroyed | `{:error, :store_destroyed}` |
| destroy | Already destroyed | `{:error, :store_destroyed}` |

---

## Memory Model

```
Store Process (GenServer)
├── Process heap: contains the Map
├── Message queue: serializes operations
└── Links: caller can link for crash notification

Map Structure:
├── Internal: Hash Array Mapped Trie (HAMT)
├── Memory: O(n) where n = number of entries
└── GC: Garbage collected with process
```

**Memory Exhaustion** (per A-005):
- `put/3` returns `{:error, :out_of_memory}` if system memory is exhausted
- Store remains consistent with prior contents on failure
- Other operations (get, delete, keys, has_key?) do not allocate significant memory
