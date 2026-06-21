//
//  EngineTests.swift
//  DoNotTrustTheAppTests
//
//  Phase 2 [static] unit tests for the pure engine + validator (plan §9).
//
//  NOTE: These tests live OUTSIDE the app source glob (repo-root `Tests/`) on
//  purpose. The Phase 2 CI workflow is build-only on the app target and does not
//  define a test target, so adding XCTest files under `DoNotTrustTheApp/` would
//  be compiled into the app target and break the build. Keeping them here lets a
//  future Mac QA pass add a test target and run them without touching the app
//  build. To run: add a test target to project.yml that sources `Tests/` plus
//  the engine/model files, or use `@testable import DoNotTrustTheApp`.
//

import XCTest
@testable import DoNotTrustTheApp

final class EngineTests: XCTestCase {

    // MARK: Helpers — build levels in code (no bundle dependency).

    private func tapButtonLevel() -> Level {
        Level(
            id: 1,
            title: "Do Not Press Start",
            instruction: "Press START to begin.",
            difficulty: .intro,
            interaction: .tapButton,
            visibleElements: [
                VisibleElement(id: "btn_start", kind: "button", label: "START", colorName: "accent"),
                VisibleElement(id: "btn_continue", kind: "button", label: "Continue", colorName: "muted")
            ],
            hiddenRule: "x",
            correctAction: CorrectAction(interaction: .tapButton, targetElementId: "btn_continue"),
            failConditions: [
                FailCondition(id: "fail_start", description: "Pressing START fails", triggerElementId: "btn_start")
            ],
            hint: "x",
            lesson: "x",
            taughtMechanic: "x",
            requiresMemoryFromLevelId: nil,
            allowedMistakesBeforeHint: 2,
            successMessage: "ok",
            failureMessage: "no",
            accessibilityNote: "x",
            appReviewRisk: "safe",
            implementationNotes: nil
        )
    }

    private func labelLevel() -> Level {
        Level(
            id: 2,
            title: "The Honest One",
            instruction: "Confirm to proceed.",
            difficulty: .easy,
            interaction: .tapButton,
            visibleElements: [
                VisibleElement(id: "btn_confirm", kind: "button", label: "Confirm", colorName: "accent"),
                VisibleElement(id: "btn_warn", kind: "button", label: "Do Not Touch", colorName: "muted"),
                VisibleElement(id: "lbl_note", kind: "label", label: "note", colorName: "muted")
            ],
            hiddenRule: "x",
            correctAction: CorrectAction(interaction: .tapButton, targetElementId: "btn_warn"),
            failConditions: [
                FailCondition(id: "fail_confirm", description: "Pressing the inviting Confirm fails", triggerElementId: "btn_confirm")
            ],
            hint: "x",
            lesson: "x",
            taughtMechanic: "x",
            requiresMemoryFromLevelId: nil,
            allowedMistakesBeforeHint: 2,
            successMessage: "ok",
            failureMessage: "no",
            accessibilityNote: "x",
            appReviewRisk: "safe",
            implementationNotes: nil
        )
    }

    private func chooseLevel() -> Level {
        Level(
            id: 3,
            title: "Pick The Quiet Door",
            instruction: "Choose the recommended option: A.",
            difficulty: .easy,
            interaction: .choose,
            visibleElements: [
                VisibleElement(id: "opt_a", kind: "button", label: "Option A", colorName: "accent", value: "A"),
                VisibleElement(id: "opt_b", kind: "button", label: "Option B", colorName: "muted", value: "B"),
                VisibleElement(id: "opt_c", kind: "button", label: "Option C", colorName: "accent", value: "C")
            ],
            hiddenRule: "x",
            correctAction: CorrectAction(interaction: .choose, targetElementId: "opt_b", expectedValue: "B"),
            failConditions: [
                FailCondition(id: "fail_wrong_choice", description: "Choosing any loud (recommended) option fails", triggerElementId: nil, onTimeout: nil, onWrongValue: true)
            ],
            hint: "x",
            lesson: "x",
            taughtMechanic: "x",
            requiresMemoryFromLevelId: 2,
            allowedMistakesBeforeHint: 2,
            successMessage: "ok",
            failureMessage: "no",
            accessibilityNote: "x",
            appReviewRisk: "safe",
            implementationNotes: nil
        )
    }

    // MARK: ActionValidator — tapButton

    func testTapCorrectTargetSucceeds() {
        XCTAssertEqual(ActionValidator.evaluate(.tap(elementId: "btn_continue"), against: tapButtonLevel()), .success)
    }

    func testTapFailTriggerFailsWithDescription() {
        let result = ActionValidator.evaluate(.tap(elementId: "btn_start"), against: tapButtonLevel())
        XCTAssertEqual(result, .failure(reason: "Pressing START fails"))
    }

    func testTapNeutralLabelIsIgnored() {
        XCTAssertEqual(ActionValidator.evaluate(.tap(elementId: "lbl_note"), against: labelLevel()), .ignored)
    }

    // MARK: ActionValidator — choose

    func testChooseExpectedValueSucceeds() {
        XCTAssertEqual(ActionValidator.evaluate(.choice(value: "B"), against: chooseLevel()), .success)
    }

    func testChooseWrongValuesFail() {
        let level = chooseLevel()
        if case .failure = ActionValidator.evaluate(.choice(value: "A"), against: level) {} else {
            XCTFail("Choosing A should fail")
        }
        if case .failure = ActionValidator.evaluate(.choice(value: "C"), against: level) {} else {
            XCTFail("Choosing C should fail")
        }
    }

    // MARK: ActionValidator — stubbed types never crash, return .ignored

    func testStubbedInteractionTypesReturnIgnored() {
        let level = tapButtonLevel()
        XCTAssertEqual(ActionValidator.evaluate(.waited(seconds: 3), against: level), .ignored)
        XCTAssertEqual(ActionValidator.evaluate(.submitCode("1234"), against: level), .ignored)
        XCTAssertEqual(ActionValidator.evaluate(.drag(elementId: "x", toX: 0.5, toY: 0.5), against: level), .ignored)
        XCTAssertEqual(ActionValidator.evaluate(.toggle(elementId: "x", isOn: true), against: level), .ignored)
        XCTAssertEqual(ActionValidator.evaluate(.recall(sequence: ["a", "b"]), against: level), .ignored)
    }

    // MARK: PuzzleEngine — attempts + isSolved

    func testAttemptsIncrementOnSuccessAndFailureNotIgnored() {
        let engine = PuzzleEngine(level: labelLevel())
        XCTAssertEqual(engine.attempts, 0)
        XCTAssertFalse(engine.isSolved)

        _ = engine.submit(.tap(elementId: "lbl_note")) // ignored
        XCTAssertEqual(engine.attempts, 0)
        XCTAssertFalse(engine.isSolved)

        _ = engine.submit(.tap(elementId: "btn_confirm")) // failure
        XCTAssertEqual(engine.attempts, 1)
        XCTAssertFalse(engine.isSolved)

        _ = engine.submit(.tap(elementId: "btn_warn")) // success
        XCTAssertEqual(engine.attempts, 2)
        XCTAssertTrue(engine.isSolved)
    }
}
