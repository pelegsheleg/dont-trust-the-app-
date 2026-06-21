# Stores/ — deferred to Phase 4

Phase 1 has no persistence. Per docs/architecture.md §6 / §7, this folder will
hold `ProgressStore.swift` and `SettingsStore.swift` (both `ObservableObject`,
JSON-backed at `Documents/save.json`). Settings in Phase 1 are local `@State`
only and are not saved.
