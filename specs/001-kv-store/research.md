# Research: Key-Value Store Implementation

**Date**: 2026-01-12 | **Feature**: 001-kv-store

## Research Questions

Based on the Technical Context and Feature Specification, the following research areas were identified:

1. **GenServer state management for KV stores** - Best patterns for in-memory storage
2. **Arbitrary key handling in Elixir** - Supporting any term as a key (including nil, maps, functions)
3. **Property-based testing for KV stores** - StreamData patterns for concurrent/stateful testing
4. **Store lifecycle and destruction** - Proper GenServer termination patterns

---

## 1. GenServer State Management

### Decision: Use Map for internal state

**Rationale**: Elixir's built-in `Map` module provides effectively O(1) amortized operations for get/put/delete (implemented as a Hash Array Mapped Trie) and supports any term as a key. This is the simplest approach that meets all requirements.

**Alternatives Considered**:
- **ETS tables**: More performant for high-concurrency reads (concurrent access without GenServer serialization), but adds complexity. Rejected per "Best Simple System" - spec doesn't require sub-millisecond reads at scale.
- **Process dictionary**: Anti-pattern in OTP; not isolated between stores.
- **Agent**: Simpler than GenServer but lacks lifecycle control (trap_exit, terminate callback).

**Implementation Pattern**:
```elixir
defmodule KvStore.Store do
  use GenServer

  # State is simply a Map
  def init(_opts), do: {:ok, %{}}

  def handle_call({:get, key}, _from, state) do
    case Map.fetch(state, key) do
      {:ok, value} -> {:reply, {:ok, value}, state}
      :error -> {:reply, :error, state}
    end
  end
end
```

---

## 2. Arbitrary Key Handling

### Decision: Use Elixir's native term comparison

**Rationale**: Elixir/Erlang `Map` already supports any term as a key using structural comparison. No special handling needed.

**Key Behaviors** (per Erlang term ordering):
- `nil` is a valid key (atom `nil`)
- Empty string `""` is a valid key
- Maps as keys are compared by content (order-independent)
- Lists as keys are compared by element order
- Functions as keys are compared by identity (implementation detail, discouraged but supported)

**Edge Case**: Mutable references (like ports, pids) can be keys but may become stale. The spec notes "key's value at storage time is used" - this is automatic with Maps.

**Alternatives Considered**:
- Wrapping keys in a custom struct for normalization: Rejected - adds complexity without benefit.
- Restricting key types: Rejected - spec explicitly requires "any data type".

---

## 3. Property-Based Testing with StreamData

### Decision: Use StreamData for property tests of core operations

**Rationale**: Constitution requires property-based testing for core operations. StreamData is the standard Elixir library.

**Key Properties to Test**:

1. **Round-trip property**: `put(k, v) |> get(k) == {:ok, v}`
2. **Idempotent delete**: `delete(k) |> delete(k)` succeeds (no error on missing)
3. **Key isolation**: Operations on key A don't affect key B
4. **Store isolation**: Operations on store A don't affect store B

**Generator Strategy**:
```elixir
# Generate arbitrary keys (any term)
def key_generator do
  one_of([
    atom(:alphanumeric),
    string(:printable),
    integer(),
    constant(nil),
    list_of(term()),
    map_of(atom(:alphanumeric), term())
  ])
end

# Generate arbitrary values (any term)
def value_generator do
  term()  # StreamData.term() generates any Erlang term
end
```

**Concurrency Testing**: Use `Task.async_stream/3` to spawn concurrent operations and verify no crashes or data corruption.

---

## 4. Store Lifecycle and Destruction

### Decision: Use GenServer.stop/1 for destruction; track destroyed state

**Rationale**: Clean process termination with optional terminate callback for cleanup logging.

**Design**:
- `destroy/1` calls `GenServer.stop(pid, :normal)`
- After stop, any operation returns `{:error, :store_destroyed}` (process no longer exists)
- No explicit "destroyed" flag needed - process death is the signal

**Error Handling for Destroyed Stores**:
```elixir
def get(store, key) do
  GenServer.call(store, {:get, key})
catch
  :exit, {:noproc, _} -> {:error, :store_destroyed}
  :exit, {:normal, _} -> {:error, :store_destroyed}
end
```

**Alternatives Considered**:
- Keeping a "destroyed" flag in state: Rejected - process is gone, can't query state.
- Using a Registry to track stores: Rejected per YAGNI - not needed for basic functionality.

---

## 5. Concurrency Model

### Decision: GenServer serialization provides sufficient concurrency control

**Rationale**: Each store is a single GenServer. All operations are serialized through the mailbox, automatically providing:
- Atomic operations at the key level
- Last-write-wins semantics (natural result of message ordering)
- No data corruption under concurrent access

**No Locks Needed**: GenServer's mailbox is the synchronization primitive.

**Performance Consideration**: Spec does not require high-throughput concurrent reads. If future requirements need it, ETS with read_concurrency could be added - but per YAGNI, not implementing now.

---

## Summary of Decisions

| Decision | Choice | Rejected Alternative |
|----------|--------|---------------------|
| Internal state | Map | ETS (too complex for requirements) |
| Key handling | Native term comparison | Custom key wrapper (unnecessary) |
| Concurrency | GenServer serialization | Explicit locks (GenServer handles this) |
| Destruction | GenServer.stop | Soft "destroyed" flag (process death is cleaner) |
| Testing | StreamData property tests | Only example-based tests (insufficient coverage) |

**All NEEDS CLARIFICATION items**: None - spec and constitution were sufficiently detailed.
