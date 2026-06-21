//
//  SampleLevel.swift
//  DoNotTrustTheApp
//
//  DEBUG-ONLY preview fixture. A single hardcoded `Level` value matching the §3
//  example ("Do Not Press Start"). Phase 2 demotes this from a production data
//  source to a SwiftUI preview fixture only: production level data now comes from
//  bundled JSON via `LevelLoader`. No production code references `Level.sample`.
//
//  Do NOT add more levels here. Multi-level content lives in Resources/Levels/*.json.
//

import Foundation

#if DEBUG
extension Level {
    /// The §3 example level. Correct/fail behavior is derived from this data.
    static let sample = Level(
        id: 1,
        title: "Do Not Press Start",
        instruction: "Press START to begin.",
        difficulty: .intro,
        interaction: .tapButton,
        visibleElements: [
            VisibleElement(id: "btn_start", kind: "button", label: "START", colorName: "accent"),
            VisibleElement(id: "btn_continue", kind: "button", label: "Continue", colorName: "muted")
        ],
        hiddenRule: "The instruction is bait. START fails. The real progress button is the understated 'Continue'.",
        correctAction: CorrectAction(
            interaction: .tapButton,
            targetElementId: "btn_continue",
            expectedValue: nil,
            minWaitSeconds: nil,
            maxWaitSeconds: nil
        ),
        failConditions: [
            FailCondition(
                id: "fail_start",
                description: "Pressing START fails",
                triggerElementId: "btn_start",
                onTimeout: nil,
                onWrongValue: nil
            )
        ],
        hint: "The app wants you to press START. Ask yourself which button it does NOT want you to press.",
        lesson: "The loudest, most obvious instruction is the trap.",
        taughtMechanic: "Decoy primary button vs. understated real action.",
        requiresMemoryFromLevelId: nil,
        allowedMistakesBeforeHint: 2,
        successMessage: "You ignored me. Good.",
        failureMessage: "You did exactly what I asked. Try not trusting me.",
        accessibilityNote: "Label both buttons by their visible text only. Do not expose which is the decoy.",
        appReviewRisk: "Safe. Plain in-game buttons, no system/payment/permission imitation.",
        implementationNotes: "Keep both buttons visually balanced; accent vs muted is the only tell."
    )
}
#endif
