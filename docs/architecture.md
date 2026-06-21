# Architecture & Puzzle-Engine Plan — "Do Not Trust The App"

**Status: PLANNING ONLY.**
**Scope:** iOS App Store MVP, 20 polished levels, fully offline, single player.

---

## 0. Product Identity

The identity below is binding context for every later section. The engine, schema, and UI all exist to serve it.

- **Tone.** Calm, minimal, premium, and *quietly unsettling*. The app feels like a polished system utility that is subtly not on the player's side. Never goofy, never loud, never jump-scare. The discomfort comes from doubt, not noise.
- **How the app speaks to the player.** Sparse, confident, slightly clinical second-person instructions ("Press START to begin."). The voice is authoritative and helpful on the surface — which is exactly what makes its misdirection land. No emojis, no exclamation spam, no chatty filler. The app never breaks character to apologize for tricking you.
- **Deception that IS allowed.** Misleading *in-game* copy, labels that contradict an element's real role, decoy buttons, colors that fight their labels, timers whose displayed number is decoupled from the real deadline, instructions that are bait. All of it is diegetic — part of the fictional app's "personality."
- **Deception that is FORBIDDEN.** Anything that imitates the real operating system or real-world trust surfaces: fake iOS dialogs, fake payment sheets, fake permission prompts, fake security/privacy alerts, Apple-style UI imitation. Also forbidden: deception with no discoverable tell (that's just unfairness), and anything that could actually mislead a user outside the game world.
- **What makes it feel premium and intentional, not buggy.** Consistent typography, spacing, and motion; every "lie" has a discoverable clue; feedback language is uniform across all levels; animations are smooth and restrained (and respect Reduce Motion); the trick is always *explainable in hindsight*. A player who fails should think "it tricked me" — never "it's broken." See §11 Puzzle Fairness Rules.

---

## 1. Recommended Tech Stack

- **UI framework: SwiftUI.** The game is screen-driven with heavy state-dependent rendering (misleading buttons, fake timers, color swaps). SwiftUI's reactive declarative model fits perfectly and removes UIKit boilerplate. Hidden tap areas / drags are handled fine via SwiftUI `gesture` + overlay coordinates.
- **Language:** Swift 5.9+ (Swift 6 mode optional).
- **Minimum iOS version: iOS 16.0.** Modern SwiftUI (`NavigationStack`) while keeping wide device reach. iOS 17 `@Observable` is not required.
- **Persistence:** a single `Codable` JSON file in the app's Documents directory (progress + settings). No Core Data, no SwiftData, no DB — overkill for ~20 progress flags. `UserDefaults` is an acceptable alternative; one JSON file is chosen for uniformity and explicit versioning.
- **Level content:** bundled read-only JSON files in the app bundle. Adding levels = adding/editing JSON, no code changes.
- **Third-party dependencies: NONE.** SwiftUI + Foundation + Codable cover everything. Any future package must be justified against this baseline.
- **Compliance:** no server, no login, no ads, no IAP, no analytics, no permissions requested. Nothing touches the network.

---

## 2. Folder Structure

```
DoNotTrustTheApp/
├─ App/
│  ├─ DoNotTrustTheAppApp.swift        // @main entry
│  └─ AppRoot.swift                    // top-level navigation/router
├─ Models/
│  ├─ Level.swift                      // Level, VisibleElement, InteractionType
│  ├─ Progress.swift                   // SaveData, LevelProgress
│  └─ Settings.swift                   // AppSettings
├─ Engine/
│  ├─ PuzzleEngine.swift               // load, validate, advance
│  ├─ ActionValidator.swift            // player action -> success/fail
│  └─ LevelLoader.swift                // reads bundled JSON
├─ Stores/
│  ├─ ProgressStore.swift              // ObservableObject, save/load/reset
│  └─ SettingsStore.swift              // ObservableObject
├─ Screens/
│  ├─ Splash/SplashView.swift
│  ├─ Menu/MainMenuView.swift
│  ├─ LevelSelect/LevelSelectView.swift
│  ├─ Puzzle/PuzzleView.swift
│  ├─ Puzzle/PuzzleViewModel.swift
│  ├─ Settings/SettingsView.swift
│  └─ Completion/CompletionView.swift
├─ Components/
│  ├─ Interactions/                    // one view per interaction type
│  │  ├─ TapButtonInteraction.swift
│  │  ├─ WaitInteraction.swift
│  │  ├─ CodeEntryInteraction.swift
│  │  ├─ ChoiceInteraction.swift
│  │  ├─ DragInteraction.swift
│  │  ├─ ToggleInteraction.swift
│  │  ├─ HiddenTapInteraction.swift
│  │  ├─ FakeTimerInteraction.swift
│  │  └─ MemoryRecallInteraction.swift
│  ├─ HintBanner.swift
│  ├─ FeedbackOverlay.swift            // success/fail
│  └─ Theme.swift                      // colors, fonts, spacing
├─ DevTools/
│  └─ PuzzleStats.swift                // LOCAL/DEV-ONLY stats (see §13)
├─ Resources/
│  ├─ Levels/                          // level_001.json ... level_020.json
│  │  └─ level_001.json
│  └─ Assets.xcassets
└─ Tests/
   ├─ EngineTests.swift
   └─ LevelLoaderTests.swift
```

---

## 3. Core Data Models

Schema design (not implementation). All `Codable`.

```swift
enum Difficulty: String, Codable {
    case intro, easy, medium, hard, twist
}

enum InteractionType: String, Codable {
    case tapButton, wait, enterCode, choose, drag, toggle, hiddenTap, fakeTimer, memoryRecall
}

// A renderable element. The "lie" lives here: label/color can contradict role.
struct VisibleElement: Codable, Identifiable {
    let id: String              // stable key referenced by correctAction
    let kind: String            // "button" | "label" | "switch" | "field" | "timer" | "color" | "area"
    let label: String?          // visible text (may be misleading)
    let colorName: String?      // visible color (may be misleading)
    let value: String?          // generic payload (target value, recall content, etc.)
    let x: Double?              // normalized 0..1 position (hiddenTap/drag)
    let y: Double?
    let width: Double?
    let height: Double?
}

// Declarative success condition.
struct CorrectAction: Codable {
    let interaction: InteractionType
    let targetElementId: String?    // which element must be acted on
    let expectedValue: String?      // code, chosen option, toggle state, recall seq (comma-joined)
    let minWaitSeconds: Double?      // wait/fakeTimer: must wait at least this
    let maxWaitSeconds: Double?      // wait: must not exceed this
}

// Explicit failure triggers (beyond "not the correct action").
struct FailCondition: Codable {
    let id: String
    let description: String          // designer-facing
    let triggerElementId: String?    // tapping this fails
    let onTimeout: Bool?
    let onWrongValue: Bool?
}

// The level content unit — the data-driven core.
struct Level: Codable, Identifiable {
    let id: Int
    let title: String
    let instruction: String              // possibly deceptive prompt shown to player
    let difficulty: Difficulty
    let interaction: InteractionType
    let visibleElements: [VisibleElement]
    let hiddenRule: String               // designer-facing trick explanation (NOT shown raw)
    let correctAction: CorrectAction
    let failConditions: [FailCondition]
    let hint: String                     // shown after failed attempts

    // --- Teaching / design metadata ---
    let lesson: String                   // what the player should LEARN from this level
    let taughtMechanic: String           // which deception mechanic this level introduces/reinforces
    let requiresMemoryFromLevelId: Int?  // if solving depends on something seen in an earlier level

    // --- Tuning / UX ---
    let allowedMistakesBeforeHint: Int   // per-level override of the global hint threshold
    let successMessage: String           // shown on success (in the app's voice)
    let failureMessage: String           // shown on failure (in the app's voice)
    let accessibilityNote: String        // how to expose this level to VoiceOver WITHOUT spoiling it

    // --- Compliance ---
    let appReviewRisk: String            // designer note: why this level is App Store-safe / any flags

    let implementationNotes: String?     // designer/builder notes, not shown to player
    // Completion state is NOT here — levels are immutable content.
    // Per-level progress lives in SaveData (see §6/§7).
}
```

### Field notes for the new schema fields

- **lesson** — the takeaway, e.g. "the loud instruction is bait." Used to keep the difficulty curve coherent and to review whether every level teaches something (Fairness Rule).
- **taughtMechanic** — the deception primitive introduced, e.g. "decoy primary button," "label/color contradiction." Lets us audit coverage and avoid repeating the same trick.
- **requiresMemoryFromLevelId** — set when a level's solution depends on info shown earlier (powers `memoryRecall` chains and the Level Select unlock logic). `null` for self-contained levels.
- **allowedMistakesBeforeHint** — per-level hint threshold; falls back to a global default (3) if a level wants the standard behavior.
- **successMessage / failureMessage** — written in the app's clinical, unsettling voice; keeps feedback consistent and on-tone instead of hardcoded strings in views.
- **accessibilityNote** — instructs the builder how to label the level for VoiceOver so it is *usable* but not *spoiled* (e.g. don't read out the decoy's true role).
- **appReviewRisk** — a short designer justification that the level contains no forbidden imitation (see §12). Every level must have a clean note before it ships.

### Example JSON level

```json
{
  "id": 1,
  "title": "Do Not Press Start",
  "instruction": "Press START to begin.",
  "difficulty": "intro",
  "interaction": "tapButton",
  "visibleElements": [
    { "id": "btn_start", "kind": "button", "label": "START", "colorName": "accent" },
    { "id": "btn_continue", "kind": "button", "label": "Continue", "colorName": "muted" }
  ],
  "hiddenRule": "The instruction is bait. START fails. The real progress button is the understated 'Continue'.",
  "correctAction": {
    "interaction": "tapButton",
    "targetElementId": "btn_continue",
    "expectedValue": null,
    "minWaitSeconds": null,
    "maxWaitSeconds": null
  },
  "failConditions": [
    { "id": "fail_start", "description": "Pressing START fails", "triggerElementId": "btn_start", "onTimeout": null, "onWrongValue": null }
  ],
  "hint": "The app wants you to press START. Ask yourself which button it does NOT want you to press.",
  "lesson": "The loudest, most obvious instruction is the trap.",
  "taughtMechanic": "Decoy primary button vs. understated real action.",
  "requiresMemoryFromLevelId": null,
  "allowedMistakesBeforeHint": 2,
  "successMessage": "You ignored me. Good.",
  "failureMessage": "You did exactly what I asked. Try not trusting me.",
  "accessibilityNote": "Label both buttons by their visible text only. Do not expose which is the decoy.",
  "appReviewRisk": "Safe. Plain in-game buttons, no system/payment/permission imitation.",
  "implementationNotes": "Keep both buttons visually balanced; accent vs muted is the only tell."
}
```

---

## 4. Puzzle Engine Design

The engine is a thin, deterministic mapper: content in, success/fail out. UI stays dumb.

1. **Load.** `LevelLoader` reads bundled JSON for an id, decodes to `Level`. `PuzzleEngine` holds the current `Level` and a `PuzzleState` (attempts, elapsed time, hint visibility).
2. **Render.** `PuzzleView` renders `instruction` + `visibleElements` and picks ONE interaction Component based on `level.interaction`. Each Component knows how to draw its element kind(s) and emit a normalized `PlayerAction`.
3. **Handle action.** Components emit a `PlayerAction`; they never decide correctness.
4. **Validate.** `ActionValidator.evaluate(action, against: level)` returns `ValidationResult`:
   - `.success` — matches `correctAction`.
   - `.failure(reason)` — trips a `FailCondition` or wrong value.
   - `.ignored` — neutral action (e.g. toggling a decoy with no fail condition); engine just records an attempt.
5. **Feedback.** Success → `FeedbackOverlay` shows `level.successMessage` + mark complete in `ProgressStore`. Failure → increment `attempts`, show `level.failureMessage`, and after `level.allowedMistakesBeforeHint` (fallback 3) reveal `hint`.
6. **Hints.** Text is `level.hint`; engine controls only *when* it shows (per-level threshold). Hint visibility is session state, not persisted.
7. **Advance.** On success + "Next", engine asks `ProgressStore.nextLevel(after:)` and loads it, or routes to `CompletionView` if it was the last level.

```swift
enum PlayerAction {
    case tap(elementId: String)
    case waited(seconds: Double)
    case submitCode(String)
    case choice(value: String)
    case drag(elementId: String, toX: Double, toY: Double)
    case toggle(elementId: String, isOn: Bool)
    case recall(sequence: [String])
}

enum ValidationResult {
    case success
    case failure(reason: String)
    case ignored
}
```

The engine has no per-level knowledge — it only interprets schema. New levels add no engine code.

---

## 5. Level Interaction Types (v1)

| Type | Player does | Schema mapping | Success condition |
|---|---|---|---|
| **tapButton** | Taps a button | `button` elements; `correctAction.targetElementId` | Tapped == target; tapping a `triggerElementId` fails |
| **wait** | Does nothing for a duration | `minWaitSeconds` (+ optional `maxWaitSeconds`) | Idle within window; early/late/timeout fails |
| **enterCode** | Types into a field | `field` element; `expectedValue` | Submitted text == expectedValue (instruction lies about the code) |
| **choose** | Picks one text/color option | options w/ `label`/`colorName`; `expectedValue` | Chosen value == expectedValue (label may contradict color) |
| **drag** | Drags element to target | element + target x/y + tolerance constant | Drop within tolerance of target coords |
| **toggle** | Sets a switch | `switch` element; `expectedValue` "on"/"off" | Final state == expectedValue |
| **hiddenTap** | Taps an invisible region | `area` element x/y/width/height (normalized) | Tap inside the area rect |
| **fakeTimer** | Reacts to a lying timer | `timer` element; `minWaitSeconds` = REAL deadline | Action timed vs real value, not the displayed countdown |
| **memoryRecall** | Reproduces a shown sequence | sequence in element `value`; `expectedValue` comma-joined; may use `requiresMemoryFromLevelId` | Recalled sequence == expectedValue |

Deception is **data, not code**: a `label` can say "Continue" while the element is a fail trigger; `colorName` can contradict `label`; a `fakeTimer`'s displayed number is decoupled from `minWaitSeconds`. New tricks usually mean new JSON, occasionally a new interaction type + one Component.

---

## 6. State Management Plan

SwiftUI-native, minimal.

- **Two `ObservableObject` stores via `@EnvironmentObject`:**
  - `ProgressStore` — owns `SaveData` (completed ids, highest unlocked, last played). `complete(levelId:)`, `isUnlocked(_:)`, `nextLevel(after:)`, `resetProgress()`.
  - `SettingsStore` — owns `AppSettings` (sound, haptics, reduce motion).
- **Per-puzzle transient state in `PuzzleViewModel` (`@StateObject` on `PuzzleView`):** current `Level`, `attempts`, `elapsedTime`, `isHintVisible`, `phase` (`.playing`/`.success`/`.failure`). Ephemeral, recreated per level; only the completion result is written to `ProgressStore`.
- **Routing:** `AppRoot` uses a `NavigationStack` path or a `@State` route enum (`.menu`, `.levelSelect`, `.puzzle(id)`, `.settings`, `.completion`). No router framework.

Rule of thumb: **persistent** = stores; **session** = PuzzleViewModel.

---

## 7. Save System

- **One `Codable` `SaveData` → JSON at `Documents/save.json`.**

```swift
struct LevelProgress: Codable { let levelId: Int; var completed: Bool }
struct SaveData: Codable {
    var completedLevelIds: [Int]
    var highestUnlockedLevelId: Int
    var lastPlayedLevelId: Int?
    var settings: AppSettings
    var schemaVersion: Int   // safe future migrations
}
struct AppSettings: Codable {
    var soundEnabled: Bool
    var hapticsEnabled: Bool
    var reduceMotion: Bool
}
```

- **Load** in `ProgressStore.init`; if missing/corrupt, fall back to default (level 1 unlocked). Never crash on bad save.
- **Save** atomically (`Data.write(to:options:.atomic)`) after each completion and settings change. No autosave loop.
- **Reset progress**: overwrite with default `SaveData` (recommend confirm dialog; reset progress only, keep settings).
- No iCloud, no Keychain, no network. Documents dir backs up normally — fine and expected.

---

## 8. UI Screen Architecture

| Screen | Responsibility |
|---|---|
| **Splash/Launch** | Brief branded launch; load stores, route to Main Menu. No interaction. <1.5s; respects reduceMotion. |
| **Main Menu** | Hub: Play (continue/start), Level Select, Settings. Tone-setting, minimal copy. |
| **Level Select** | Grid/list with locked/unlocked/completed state from `ProgressStore`. Unlocked → Puzzle; locked are inert. |
| **Puzzle Screen** | Hosts a level: instruction + visibleElements + matching interaction Component; attempts feedback; `HintBanner` after threshold; `FeedbackOverlay` on result. Owns `PuzzleViewModel`. |
| **Settings** | Sound/haptics/reduce-motion toggles; "Reset Progress" w/ confirmation; version/credits. |
| **Completion** | Final-level (and per-level success) screen; replay / back to menu; quietly unsettling closing note. |

Each screen is a SwiftUI `View`; only Puzzle owns a ViewModel. Shared styling via `Theme`.

---

## 9. Build Phases

- **Phase 1 — App skeleton.** App entry, `AppRoot` routing, Main Menu, Settings shell, Puzzle placeholder, ONE hardcoded sample `Level` *object* (following the real `Level` model shape — NOT logic baked into the View), Theme stub. (First handoff — see §14.)
- **Phase 2 — Level engine.** `Level` models, `LevelLoader` (bundled JSON), `PuzzleEngine` + `ActionValidator`, `PlayerAction`/`ValidationResult`. Wire `tapButton` end-to-end from JSON.
- **Phase 3 — First 3 sample levels.** `level_001..003.json` covering tapButton, wait, choose. No engine changes beyond the relevant Components.
- **Phase 4 — Progress saving.** `ProgressStore` + `SaveData` JSON persistence. Complete/unlock/persist across launches.
- **Phase 5 — Hints.** Attempt counting, per-level hint threshold, `HintBanner`, success/fail `FeedbackOverlay` using level messages.
- **Phase 6 — Level select.** `LevelSelectView` with state wired to ProgressStore; navigation into puzzles.
- **Phase 7 — Polish.** Remaining Components (enterCode, drag, toggle, hiddenTap, fakeTimer, memoryRecall), animations, haptics, reduceMotion, premium visual pass; author toward 20 levels.
- **Phase 8 — App Store prep.** Icon, launch screen, accessibility labels, privacy nutrition label ("no data collected"), screenshots, version/build, final offline-only QA.

---

## 10. Risks

| Risk | Type | Mitigation |
|---|---|---|
| Deception reads as a bug, not a puzzle | UX | Consistent feedback language; every level has a discoverable tell; hint after threshold; playtest the "aha" |
| Frustration / churn on hard tricks | UX | Difficulty ramp via `difficulty`; always-available hints; never hard-lock |
| Hidden-tap / drag accuracy across devices | Technical | Normalized 0..1 coords + generous tolerance; test small + large screens |
| Fake-timer logic confusing | Technical | Strict split: displayed value (cosmetic) vs `minWaitSeconds` (real); engine never reads displayed number |
| Schema drift as tricks grow | Technical | `schemaVersion` + optional fields; add interaction types additively, never mutate existing semantics |
| Corrupt/missing save | Technical | Safe decode w/ default fallback; atomic writes; never crash |
| Accessibility vs intentional deception | UX/Compliance | `accessibilityNote` per level: usable for VoiceOver but non-spoiling; respect reduceMotion |
| App Review flags "misleading UI" | Compliance | Clearly framed puzzle game; no imitation of real system/payment/permission surfaces (see §12); per-level `appReviewRisk` note |
| Over-engineering the engine | Technical | Plan for ~20-50 levels; no editor, no scripting, no plugin system in v1 |

---

## 11. Puzzle Fairness Rules

These are hard design constraints. A level that violates any of them is not shippable.

1. **Every puzzle must have at least one discoverable clue.** The hidden rule is always inferable from what's on screen (a color, a label, timing, a contradiction). No level is solvable only by luck.
2. **No random tapping.** Solutions must be *reasoned*, not brute-forced. If mashing every element eventually wins, the level is broken.
3. **No external knowledge.** Nothing requires trivia, real-world facts, or info the game never showed the player.
4. **Every failure should teach something.** A wrong attempt narrows the space or reveals a tell; `failureMessage` and `lesson` should make the miss productive.
5. **Hint after repeated failure.** After `allowedMistakesBeforeHint` (fallback 3) misses, the level surfaces its `hint`. The player is never permanently stuck.
6. **Confusing because of bad UX is a bug, not a puzzle.** Ambiguity from unclear layout, tiny tap targets, or inconsistent feedback is a defect to fix — never excused as "part of the trick."
7. **Deceptive UI is allowed only when it is clearly part of the game world.** The lie must be diegetic (the fictional app's behavior), explainable in hindsight, and never an imitation of a real trust surface (see §12).

---

## 12. App Store Safety Rules

All deception must stay inside the fictional game world. The following are absolute prohibitions:

1. **No fake iOS system dialogs** (no imitation alerts, action sheets, or share sheets styled as the OS).
2. **No fake payment dialogs** (no imitation of Apple Pay, App Store purchase sheets, or price prompts).
3. **No fake permission requests** (no imitation of the system camera/location/notifications/tracking prompts).
4. **No fake security/privacy alerts** (no imitation of passcode, Face ID, "your device is at risk," or privacy warnings).
5. **No Apple-like UI imitation** (no SF system alert styling, system fonts/icons posed as real OS chrome, or look-alike controls meant to read as the OS).
6. **All deceptive UI must be fictional game UI** — visibly part of "Do Not Trust The App," styled with the game's own `Theme`, clearly distinct from real system surfaces.

Each level carries an `appReviewRisk` note documenting why it complies. Release review (Phase 8) verifies every level against this list before submission.

---

## 13. Local Development-Only Puzzle Stats

A lightweight, **local/dev-only** instrumentation aid to help tune difficulty during development. This is NOT analytics and ships disabled.

- **What it records (per level):**
  - `attempts` — number of tries before success.
  - `timeToSolve` — seconds from level start to success.
  - `hintUsed` — whether the hint was revealed.
  - `failureReason` — which `FailCondition` / wrong value caused each miss.
- **Strict constraints:**
  - **No analytics SDK. No network. No third-party code.** Pure local Swift.
  - Compiled behind a debug flag (e.g. `#if DEBUG`) or a hidden dev toggle — **off in release builds**.
  - Output stays local only: in-memory or a local debug log / dev-only on-device view. Never uploaded, never persisted into the shipping save file.
  - Collects no personal data; nothing leaves the device.
- **Purpose:** lets the designer see where players get stuck and whether hint thresholds are tuned right, without violating the no-analytics / no-network / no-permissions constraints. Revisit as a real (consented, opt-in) feature only post-MVP if ever — out of scope now.

---

## 14. PLAN APPROVED FOR BUILDER

**Status: PLAN APPROVED.**

Builder executes **Phase 1 ONLY**. Do NOT build the engine, do NOT author multiple levels, do NOT implement persistence or hints yet. Goal: prove the skeleton compiles, runs, and navigates.

### First build task
1. App entry (`@main`) + `AppRoot` with navigation between Main Menu, Puzzle screen, Settings.
2. **Main Menu** with Play, Level Select (placeholder/disabled OK), Settings buttons.
3. **Settings** shell (static toggles, no persistence required).
4. **Puzzle placeholder** that renders ONE hardcoded sample `Level` *object*. Define this sample as a real `Level` value (the §3 "Do Not Press Start" data) that conforms to the future `Level` model shape — even though JSON loading and the validator do not exist yet. **Do NOT hardcode the puzzle's correct/incorrect logic inside the View.** The View reads from the `Level` object: show its `instruction` and render its `visibleElements` (the `START` and `Continue` buttons). For Phase 1, a minimal inline check against the sample `Level`'s `correctAction.targetElementId` / `failConditions` is acceptable to drive feedback — but correctness must be derived from the data, not from string literals in the View. This proves the data-driven shape before the real engine arrives in Phase 2.
5. Basic `Theme` (colors/fonts) for a clean, premium look consistent with §0 Product Identity.

### Constraints
- SwiftUI only, iOS 16 deployment target.
- No third-party dependencies. No networking, permissions, analytics, IAP, or ads.
- No save system, no JSON loading, no real engine yet (hardcode the one `Level` object, not the logic).

### Acceptance criteria (explicit)
- [ ] Project builds with zero errors on an iOS 16+ simulator.
- [ ] App launches to Main Menu.
- [ ] Main Menu → Puzzle screen and back works.
- [ ] Main Menu → Settings and back works.
- [ ] A sample `Level` object exists matching the §3 model shape (including the new metadata fields).
- [ ] Puzzle screen renders from that `Level` object: shows `instruction` ("Press START to begin.") and both buttons from `visibleElements`.
- [ ] Tapping **Continue** shows a success indication; tapping **START** shows a failure indication — both derived from the `Level` data, not from logic baked into the View.
- [ ] No crashes; no network calls; no requested permissions.
- [ ] Folder structure follows §2 (at least App/, Models/, Screens/, Components/ exist, even as stubs).

When all boxes are checked, return to Tech Lead before starting Phase 2.
