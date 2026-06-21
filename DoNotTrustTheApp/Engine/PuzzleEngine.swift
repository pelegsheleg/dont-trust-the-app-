//
//  PuzzleEngine.swift
//  DoNotTrustTheApp
//
//  Phase 2. The deterministic owner of "which level is loaded" and the transient
//  state of the current attempt. It is a thin mapper per architecture §4: content
//  in, result out. It owns no rendering and no persistence; the SwiftUI-facing
//  wrapper is `PuzzleViewModel`. See docs/plans/phase-2.md §1.
//
//  This file also declares the normalized `PlayerAction` and `ValidationResult`
//  types (architecture §4 / plan §2). They live next to the engine for Phase 2.
//

import Foundation

// MARK: - Normalized player action (architecture §4)

/// A normalized action emitted by the UI. The View never decides correctness;
/// it only describes what the player did. `ActionValidator` interprets it.
enum PlayerAction {
    case tap(elementId: String)
    case waited(seconds: Double)
    case submitCode(String)
    case choice(value: String)
    case drag(elementId: String, toX: Double, toY: Double)
    case toggle(elementId: String, isOn: Bool)
    case recall(sequence: [String])
}

// MARK: - Validation result (architecture §4)

/// The outcome of validating a `PlayerAction` against a `Level`.
/// `Equatable` so tests (and the VM) can compare results directly.
enum ValidationResult: Equatable {
    case success
    case failure(reason: String)
    case ignored
}

// MARK: - Puzzle engine

/// Pure (no SwiftUI) per-session engine for a single loaded level.
/// Deterministic: the same `Level` + same `PlayerAction` always yields the same
/// `ValidationResult` (no randomness, no clock reads for `tapButton`).
final class PuzzleEngine {

    /// The level currently loaded into the engine.
    private(set) var currentLevel: Level

    /// Count of non-`.ignored` actions submitted this session.
    /// Incremented on `.success` and `.failure`; `.ignored` does NOT increment.
    /// (Used by later phases for hint thresholds; Phase 2 only tracks it.)
    private(set) var attempts: Int

    /// Result of the most recent submitted action, or nil before any submission.
    private(set) var lastResult: ValidationResult?

    /// Build an engine positioned on a specific loaded level.
    init(level: Level) {
        self.currentLevel = level
        self.attempts = 0
        self.lastResult = nil
    }

    /// Submit a normalized player action. Validates against the current level,
    /// updates `attempts`/`lastResult`, and returns the result for the caller.
    @discardableResult
    func submit(_ action: PlayerAction) -> ValidationResult {
        let result = ActionValidator.evaluate(action, against: currentLevel)
        lastResult = result
        switch result {
        case .success, .failure:
            attempts += 1
        case .ignored:
            break // neutral actions do not count as attempts (plan §1/§2)
        }
        return result
    }

    /// Whether the current level has been solved this session.
    var isSolved: Bool { lastResult == .success }
}

// MARK: - Advancing (Phase 2 minimal hook)

extension PuzzleEngine {
    /// Returns the next level by ascending `id` from the loader, or nil if this
    /// was the last loaded level. Phase 2 does NOT persist anything; it only
    /// reads the in-memory ordered list from the loader. Phase 4 replaces the
    /// body (highest-unlocked / persistence) without changing callers.
    func nextLevel(using loader: LevelLoader) -> Level? {
        let levels = loader.loadAllLevels() // already sorted by id ascending
        guard let index = levels.firstIndex(where: { $0.id == currentLevel.id }) else {
            return nil
        }
        let next = index + 1
        return next < levels.count ? levels[next] : nil
    }
}
