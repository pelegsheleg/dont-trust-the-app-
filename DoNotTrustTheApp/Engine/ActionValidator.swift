//
//  ActionValidator.swift
//  DoNotTrustTheApp
//
//  Phase 2. A stateless, pure function: given a normalized `PlayerAction` and a
//  `Level`, return a `ValidationResult`. This is the correctness logic moved out
//  of `PuzzleView`. See docs/plans/phase-2.md §2 / architecture §4.
//
//  Result precedence: success > failure > ignored.
//   - `tapButton` is FULLY implemented.
//   - `choose` is implemented minimally (compare chosen value to expectedValue).
//   - all other (action, interaction) pairs return a safe `.ignored` placeholder.
//
//  The switch over `PlayerAction` is exhaustive so adding an interaction later is
//  a compile-time prompt, not a silent gap. Never crashes, never `fatalError`.
//

import Foundation

struct ActionValidator {

    /// Evaluate a normalized action against a level's declarative rules.
    static func evaluate(_ action: PlayerAction, against level: Level) -> ValidationResult {
        switch action {

        // MARK: tapButton — fully implemented (plan §2)
        case let .tap(elementId):
            return evaluateTap(elementId: elementId, against: level)

        // MARK: choose — minimal implementation (plan §2)
        case let .choice(value):
            return evaluateChoice(value: value, against: level)

        // MARK: Declared but not validated this phase. Return a safe, neutral
        // result so an unfinished interaction never crashes or blocks the UI.
        case .waited:
            return .ignored // TODO Phase 7: wait / fakeTimer validation
        case .submitCode:
            return .ignored // TODO Phase 7: enterCode validation
        case .drag:
            return .ignored // TODO Phase 7: drag validation
        case .toggle:
            return .ignored // TODO Phase 7: toggle validation
        case .recall:
            return .ignored // TODO Phase 7: memoryRecall validation
        }
    }

    // MARK: - tapButton

    private static func evaluateTap(elementId: String, against level: Level) -> ValidationResult {
        // Success: correct interaction + correct target.
        if level.correctAction.interaction == .tapButton,
           level.correctAction.targetElementId == elementId {
            return .success
        }
        // Failure: tapping an element declared as a fail trigger.
        if let matched = level.failConditions.first(where: { $0.triggerElementId == elementId }) {
            return .failure(reason: matched.description)
        }
        // Neutral: an element with no declared correct/fail role (e.g. a label).
        return .ignored
    }

    // MARK: - choose (minimal)

    private static func evaluateChoice(value: String, against level: Level) -> ValidationResult {
        guard level.correctAction.interaction == .choose else {
            // A choice on a non-choose level is neutral for Phase 2.
            return .ignored
        }
        // Success: chosen value matches the expected value.
        if let expected = level.correctAction.expectedValue, value == expected {
            return .success
        }
        // Wrong value: fail if a fail condition covers wrong values, otherwise a
        // generic wrong-value failure (plan §2: wrong choice fails).
        if let matched = level.failConditions.first(where: { $0.onWrongValue == true }) {
            return .failure(reason: matched.description)
        }
        return .failure(reason: "wrong value")
    }
}
