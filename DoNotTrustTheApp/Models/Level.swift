//
//  Level.swift
//  DoNotTrustTheApp
//
//  Core data models for a level. Phase 1: model shapes only, decoded/loaded
//  in a later phase. These types are Codable so JSON loading (Phase 2) needs
//  no further changes. See docs/architecture.md §3.
//

import Foundation

/// Coarse difficulty bucket used to keep the curve coherent.
enum Difficulty: String, Codable {
    case intro
    case easy
    case medium
    case hard
    case twist
}

/// The interaction primitive a level uses. Phase 1 only renders `tapButton`,
/// but the full set is declared so the schema is stable.
enum InteractionType: String, Codable {
    case tapButton
    case wait
    case enterCode
    case choose
    case drag
    case toggle
    case hiddenTap
    case fakeTimer
    case memoryRecall
}

/// A renderable element. The "lie" lives here: `label`/`colorName` may
/// deliberately contradict the element's real role.
struct VisibleElement: Codable, Identifiable {
    let id: String              // stable key referenced by correctAction / failConditions
    let kind: String            // "button" | "label" | "switch" | "field" | "timer" | "color" | "area"
    let label: String?          // visible text (may be misleading)
    let colorName: String?      // visible color name (may be misleading)
    let value: String?          // generic payload (target value, recall content, etc.)
    let x: Double?              // normalized 0..1 position (hiddenTap/drag)
    let y: Double?
    let width: Double?
    let height: Double?

    init(
        id: String,
        kind: String,
        label: String? = nil,
        colorName: String? = nil,
        value: String? = nil,
        x: Double? = nil,
        y: Double? = nil,
        width: Double? = nil,
        height: Double? = nil
    ) {
        self.id = id
        self.kind = kind
        self.label = label
        self.colorName = colorName
        self.value = value
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

/// Declarative success condition. Correctness is data, never View logic.
struct CorrectAction: Codable {
    let interaction: InteractionType
    let targetElementId: String?    // which element must be acted on
    let expectedValue: String?      // code, chosen option, toggle state, recall seq (comma-joined)
    let minWaitSeconds: Double?      // wait/fakeTimer: must wait at least this
    let maxWaitSeconds: Double?      // wait: must not exceed this

    init(
        interaction: InteractionType,
        targetElementId: String? = nil,
        expectedValue: String? = nil,
        minWaitSeconds: Double? = nil,
        maxWaitSeconds: Double? = nil
    ) {
        self.interaction = interaction
        self.targetElementId = targetElementId
        self.expectedValue = expectedValue
        self.minWaitSeconds = minWaitSeconds
        self.maxWaitSeconds = maxWaitSeconds
    }
}

/// Explicit failure trigger (beyond "not the correct action").
struct FailCondition: Codable, Identifiable {
    let id: String
    let description: String          // designer-facing
    let triggerElementId: String?    // acting on this fails
    let onTimeout: Bool?
    let onWrongValue: Bool?

    init(
        id: String,
        description: String,
        triggerElementId: String? = nil,
        onTimeout: Bool? = nil,
        onWrongValue: Bool? = nil
    ) {
        self.id = id
        self.description = description
        self.triggerElementId = triggerElementId
        self.onTimeout = onTimeout
        self.onWrongValue = onWrongValue
    }
}

/// The level content unit — the data-driven core. Levels are immutable content;
/// per-level progress lives elsewhere (Phase 4).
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
    let lesson: String                   // what the player should LEARN
    let taughtMechanic: String           // which deception mechanic this introduces/reinforces
    let requiresMemoryFromLevelId: Int?  // if solving depends on an earlier level

    // --- Tuning / UX ---
    let allowedMistakesBeforeHint: Int   // per-level hint threshold (fallback 3)
    let successMessage: String           // shown on success (app's voice)
    let failureMessage: String           // shown on failure (app's voice)
    let accessibilityNote: String        // how to expose to VoiceOver without spoiling

    // --- Compliance ---
    let appReviewRisk: String            // why this level is App Store-safe

    let implementationNotes: String?     // designer/builder notes, not shown to player
}
