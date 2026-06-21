# Engine/

The data-driven puzzle engine (Phase 2). Per docs/architecture.md §4 / §9:

- `PuzzleEngine.swift` — owns the current `Level` + per-session attempt state;
  calls the validator and exposes `submit`/`isSolved`/`nextLevel`. Also declares
  `PlayerAction` and `ValidationResult`.
- `ActionValidator.swift` — pure `evaluate(action, against:)`. Full `tapButton`,
  minimal `choose`; other interaction types are declared but safely stubbed
  (`.ignored`) until later phases.
- `LevelLoader.swift` — reads bundled level JSON, decodes per-file, returns
  levels sorted by `id`; missing/corrupt files are skipped without crashing.

The View no longer decides correctness; it sends `PlayerAction`s through
`PuzzleViewModel` -> `PuzzleEngine` -> `ActionValidator`.
