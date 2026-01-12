# Tasks: Key-Value Store

**Input**: Design documents from `/specs/001-kv-store/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: REQUIRED per constitution (Test-First Development is NON-NEGOTIABLE)

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Validation Gate (REQUIRED after every task)

**After EVERY task that modifies code**, run the validation suite:

```bash
mix format --check-formatted && mix credo && mix dialyzer && mix test
```

| Phase | mix test | mix credo | mix dialyzer |
|-------|----------|-----------|--------------|
| After writing tests (TDD red phase) | ❌ Expected to FAIL | ✅ Must PASS | ✅ Must PASS |
| After implementation | ✅ Must PASS | ✅ Must PASS | ✅ Must PASS |
| After any refactoring | ✅ Must PASS | ✅ Must PASS | ✅ Must PASS |

**Rules**:
- Do NOT proceed to the next task if validation fails (except expected test failures in TDD red phase)
- Fix any credo/dialyzer warnings immediately before moving on
- Commit only after validation passes
- **First dialyzer run**: Will build PLT (takes 2-5 minutes) - this is normal and only happens once

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

Per plan.md, this is a standard Mix library project at repo root:

```text
mix.exs                      # Project configuration
lib/
├── kv_store.ex              # Main public API module
└── kv_store/
    └── store.ex             # GenServer implementation
test/
├── test_helper.exs          # Test configuration
├── kv_store_test.exs        # Public API tests
└── store_test.exs           # GenServer unit tests + property tests
```

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [X] T001 Create Mix project with `mix new . --app kv_store` in repository root
- [X] T002 Configure mix.exs with Elixir 1.15+ requirement, StreamData, dialyxir, and credo as dev dependencies; run `mix deps.get`
- [X] T003 [P] Configure .formatter.exs with line length 98 per constitution
- [X] T004 [P] Create test/test_helper.exs with ExUnit configuration

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core GenServer infrastructure and `new/0` that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete. All tests require a store instance via `new/0`.

**Bootstrap Exception**: T008 implements `new/0` before its test (T009) because all tests require `new/0` to create a store. This is a justified TDD exception - the test for `new/0` usability is written immediately after.

- [X] T005 Create lib/kv_store/store.ex with GenServer skeleton (use GenServer, init/1 returning empty map)
- [X] T006 Create lib/kv_store.ex with module stub and @moduledoc
- [X] T007 Add type specs to lib/kv_store.ex (@type store, key, value per data-model.md)
- [X] T008 Implement KvStore.new/0 using GenServer.start_link in lib/kv_store.ex with @doc and @spec
- [X] T009 Write test for new/0 returns {:ok, pid} and store is usable (US5 scenario 1) in test/kv_store_test.exs

**Checkpoint**: Foundation ready - GenServer skeleton and `new/0` exist and tested, user story tests can now create stores

---

## Phase 3: User Story 1 - Store and Retrieve Values (Priority: P1) MVP

**Goal**: Store a value with a key and retrieve it later; replace existing values on re-store

**Independent Test**: Store values with various key types, verify retrieval returns correct values, verify "not found" is distinct from nil

### Tests for User Story 1 (TDD - Write FIRST, must FAIL)

- [X] T010 [P] [US1] Write test for put/get round-trip in test/kv_store_test.exs
- [X] T011 [P] [US1] Write test for get on missing key returns :error in test/kv_store_test.exs
- [X] T012 [P] [US1] Write test for put replaces existing value in test/kv_store_test.exs
- [X] T013 [P] [US1] Write test for nil as valid key in test/kv_store_test.exs
- [X] T014 [P] [US1] Write test for empty string as valid key in test/kv_store_test.exs
- [X] T015 [P] [US1] Write test for nil as valid value (distinct from not found) in test/kv_store_test.exs
- [X] T016 [P] [US1] Write property test for round-trip with StreamData in test/store_test.exs

### Implementation for User Story 1

- [X] T017 [US1] Implement handle_call for {:put, key, value} in lib/kv_store/store.ex
- [X] T018 [US1] Implement handle_call for {:get, key} in lib/kv_store/store.ex
- [X] T019 [US1] Implement KvStore.put/3 public API in lib/kv_store.ex with @doc and @spec
- [X] T020 [US1] Implement KvStore.get/2 public API in lib/kv_store.ex with @doc and @spec
- [X] T021 [US1] Run tests and verify all US1 tests pass

**Checkpoint**: User Story 1 complete - can store and retrieve values with any key/value type

---

## Phase 4: User Story 2 - Delete Keys (Priority: P2)

**Goal**: Remove a key and its value from the store; silent success on missing keys

**Independent Test**: Store a key, delete it, verify retrieval returns not found; verify delete on missing key succeeds

**Dependency**: Tests require US1 implementation (put/get) to set up test data

### Tests for User Story 2 (TDD - Write FIRST, must FAIL)

- [X] T022 [P] [US2] Write test for delete removes key in test/kv_store_test.exs
- [X] T023 [P] [US2] Write test for delete on missing key succeeds silently in test/kv_store_test.exs
- [X] T024 [P] [US2] Write test for delete doesn't affect other keys in test/kv_store_test.exs

### Implementation for User Story 2

- [X] T025 [US2] Implement handle_call for {:delete, key} in lib/kv_store/store.ex
- [X] T026 [US2] Implement KvStore.delete/2 public API in lib/kv_store.ex with @doc and @spec
- [X] T027 [US2] Run tests and verify all US2 tests pass

**Checkpoint**: User Story 2 complete - can delete keys (idempotent)

---

## Phase 5: User Story 3 - List All Keys (Priority: P3)

**Goal**: Retrieve all keys currently stored; empty list for empty store

**Independent Test**: Store several keys, verify keys/1 returns all of them; verify empty store returns empty list

**Dependency**: Tests require US1 implementation (put) and US2 (delete) to set up test data

### Tests for User Story 3 (TDD - Write FIRST, must FAIL)

- [X] T028 [P] [US3] Write test for keys on empty store returns empty list in test/kv_store_test.exs
- [X] T029 [P] [US3] Write test for keys returns all stored keys in test/kv_store_test.exs
- [X] T030 [P] [US3] Write test for keys excludes deleted keys in test/kv_store_test.exs

### Implementation for User Story 3

- [X] T031 [US3] Implement handle_call for :keys in lib/kv_store/store.ex
- [X] T032 [US3] Implement KvStore.keys/1 public API in lib/kv_store.ex with @doc and @spec
- [X] T033 [US3] Run tests and verify all US3 tests pass

**Checkpoint**: User Story 3 complete - can enumerate all keys

---

## Phase 6: User Story 4 - Check Key Existence (Priority: P4)

**Goal**: Check if a key exists without retrieving its value

**Independent Test**: Store a key, verify has_key? returns true; verify has_key? returns false for missing

**Dependency**: Tests require US1 implementation (put) to set up test data

### Tests for User Story 4 (TDD - Write FIRST, must FAIL)

- [X] T034 [P] [US4] Write test for has_key? returns true for existing key in test/kv_store_test.exs
- [X] T035 [P] [US4] Write test for has_key? returns false for missing key in test/kv_store_test.exs
- [X] T036 [P] [US4] Write test for has_key? returns true when value is nil in test/kv_store_test.exs

### Implementation for User Story 4

- [X] T037 [US4] Implement handle_call for {:has_key, key} in lib/kv_store/store.ex
- [X] T038 [US4] Implement KvStore.has_key?/2 public API in lib/kv_store.ex with @doc and @spec
- [X] T039 [US4] Run tests and verify all US4 tests pass

**Checkpoint**: User Story 4 complete - can check key existence

---

## Phase 7: User Story 5 - Store Lifecycle (Priority: P5)

**Goal**: Destroy store instances; multiple isolated stores; error on destroyed store operations

**Independent Test**: Create store, add data, destroy, verify operations return error; verify two stores are isolated

**Note**: `new/0` is in Foundational phase. This story focuses on `destroy/1`, isolation, and error handling.

**Dependency**: Tests require US1 implementation (put/get) to verify store behavior

### Tests for User Story 5 (TDD - Write FIRST, must FAIL)

- [X] T040 [P] [US5] Write test for store isolation (two stores don't share data) in test/kv_store_test.exs
- [X] T041 [P] [US5] Write test for destroy/1 makes store unusable in test/kv_store_test.exs
- [X] T042 [P] [US5] Write test for operations on destroyed store return {:error, :store_destroyed} in test/kv_store_test.exs

### Implementation for User Story 5

- [X] T043 [US5] Implement KvStore.destroy/1 using GenServer.stop in lib/kv_store.ex with @doc and @spec
- [X] T044 [US5] Add try/catch for :noproc to all public API functions for destroyed store handling in lib/kv_store.ex
- [X] T045 [US5] Run tests and verify all US5 tests pass

**Checkpoint**: User Story 5 complete - full lifecycle management

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [X] T046 [P] Add property test for store isolation with StreamData in test/store_test.exs
- [X] T047 [P] Add property test for key isolation (operations on key A don't affect key B) in test/store_test.exs
- [X] T048 [P] Add concurrency test verifying FR-011 (no data corruption) and FR-012 (last-write-wins) using Task.async_stream in test/store_test.exs
- [X] T049 Run mix format and verify no changes needed
- [X] T050 Run mix credo and fix any warnings per constitution
- [X] T051 Run mix dialyzer and fix any warnings per constitution
- [X] T052 Verify all @doc and @spec annotations are complete per constitution
- [X] T053 Create README.md with quickstart examples per constitution
- [X] T054 Run full test suite with mix test and verify all pass
- [X] T055 Validate quickstart.md examples work in iex

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-7)**: All depend on Foundational phase completion
  - Must proceed in priority order: P1 → P2 → P3 → P4 → P5
  - Tests have implicit dependencies on earlier story implementations
- **Polish (Phase 8)**: Depends on all user stories being complete

### User Story Dependencies

⚠️ **Important**: While implementations could theoretically be parallel, tests depend on earlier implementations:

- **User Story 1 (P1)**: Can start after Foundational - No dependencies on other stories
- **User Story 2 (P2)**: Tests use `put/get` from US1 - Start after US1 complete
- **User Story 3 (P3)**: Tests use `put` from US1 and `delete` from US2 - Start after US2 complete
- **User Story 4 (P4)**: Tests use `put` from US1 - Can start after US1 complete (parallel with US2/US3)
- **User Story 5 (P5)**: Tests use `put/get` from US1 - Can start after US1 complete (parallel with US2/US3/US4)

### Recommended Execution Order (Single Developer)

```
Phase 1 → Phase 2 → US1 → US2 → US3 → US4 → US5 → Phase 8
```

### Within Each User Story

- Tests MUST be written FIRST and FAIL before implementation (TDD per constitution)
- GenServer handlers before public API
- Public API with @doc and @spec
- **Run validation gate after EVERY task** (`mix format --check-formatted && mix credo && mix dialyzer && mix test`)
- After test tasks: credo/dialyzer must pass, tests expected to fail
- After implementation tasks: ALL validation must pass
- Story complete before moving to next priority

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel (T003, T004)
- All test tasks within a story marked [P] can run in parallel
- After US1 is complete: US4 and US5 can run parallel to US2/US3

---

## Parallel Example: User Story 1

```bash
# Launch all tests for User Story 1 together (TDD - must fail first):
Task: "T010 Write test for put/get round-trip in test/kv_store_test.exs"
Task: "T011 Write test for get on missing key returns :error in test/kv_store_test.exs"
Task: "T012 Write test for put replaces existing value in test/kv_store_test.exs"
Task: "T013 Write test for nil as valid key in test/kv_store_test.exs"
Task: "T014 Write test for empty string as valid key in test/kv_store_test.exs"
Task: "T015 Write test for nil as valid value in test/kv_store_test.exs"
Task: "T016 Write property test for round-trip with StreamData in test/store_test.exs"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - includes `new/0`)
3. Complete Phase 3: User Story 1 (put/get)
4. **STOP and VALIDATE**: Test User Story 1 independently with `mix test`
5. Deploy/demo if ready - can store and retrieve values

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready (includes `new/0`)
2. Add User Story 1 (put/get) → Test → MVP!
3. Add User Story 2 (delete) → Test → Deploy
4. Add User Story 3 (keys) → Test → Deploy
5. Add User Story 4 (has_key?) → Test → Deploy
6. Add User Story 5 (destroy, isolation) → Test → Deploy
7. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers after US1 is complete:

1. Team completes Setup + Foundational + US1 together
2. Once US1 is done:
   - Developer A: User Story 2 → User Story 3
   - Developer B: User Story 4 + User Story 5 (can run parallel to US2/US3)
3. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story is independently completable and testable
- TDD is MANDATORY per constitution - tests must fail before implementation
- **VALIDATION GATE**: Run `mix format --check-formatted && mix credo && mix dialyzer && mix test` after EVERY task
- Do NOT proceed if validation fails (except expected TDD test failures)
- Commit only after validation passes
- Stop at any checkpoint to validate story independently
- `new/0` is in Foundational phase because all tests need it
