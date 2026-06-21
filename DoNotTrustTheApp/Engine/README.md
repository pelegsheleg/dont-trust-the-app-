# Engine/ — deferred to Phase 2

Phase 1 does not build the engine. Per docs/architecture.md §4 / §9, this folder
will hold:

- `PuzzleEngine.swift` — load, validate, advance
- `ActionValidator.swift` — player action -> success/fail
- `LevelLoader.swift` — reads bundled JSON

For Phase 1, correctness is derived inline from the sample `Level` data inside
`Screens/Puzzle/PuzzleView.swift` (a permitted Phase 1 stand-in, §14).
