# Resources/Levels/

Bundled read-only level JSON per docs/architecture.md §2 / §3. Phase 2 ships the
first three sample levels:

- `level_001.json` — "Do Not Press Start" (tapButton)
- `level_002.json` — "The Honest One" (tapButton)
- `level_003.json` — "Pick The Quiet Door" (choose)

`LevelLoader` decodes one `Level` per file and returns them sorted by `id`. File
order is not load-bearing — `id` is the source of truth for ordering. Adding a
level means adding a JSON file here; no code change is required.
