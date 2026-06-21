//
//  PuzzleViewModel.swift
//  DoNotTrustTheApp
//
//  Phase 2. The SwiftUI-facing wrapper around the pure `PuzzleEngine`
//  (architecture §6). It republishes only the slice of state the View renders so
//  the engine stays UI-free and unit-testable. See docs/plans/phase-2.md §5.
//
//  Phase 2 keeps the VM minimal: level, lastResult, phase, send. No hint
//  visibility, timers, or persistence (those are later phases).
//

import Foundation
import Combine

@MainActor
final class PuzzleViewModel: ObservableObject {

    /// Coarse UI phase derived from the latest validation result.
    enum Phase { case playing, success, failure }

    /// The loaded level the View renders from.
    @Published private(set) var level: Level

    /// Result of the most recent submitted action; drives feedback text.
    @Published private(set) var lastResult: ValidationResult?

    /// Current UI phase. `.ignored` keeps this `.playing` (no feedback flash).
    @Published private(set) var phase: Phase = .playing

    private let engine: PuzzleEngine

    init(level: Level) {
        self.level = level
        self.engine = PuzzleEngine(level: level)
    }

    /// View calls this; the VM forwards to the engine and maps the result to a
    /// `phase`. Once the level is solved, further actions are ignored so the
    /// screen never reverts from success to failure (plan logic rules).
    func send(_ action: PlayerAction) {
        guard phase != .success else { return }

        let result = engine.submit(action)
        lastResult = result

        switch result {
        case .success:
            phase = .success
        case .failure:
            phase = .failure
        case .ignored:
            phase = .playing // neutral action: no feedback flash
        }
    }
}
