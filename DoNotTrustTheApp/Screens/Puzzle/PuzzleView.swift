//
//  PuzzleView.swift
//  DoNotTrustTheApp
//
//  Phase 1 puzzle screen. Renders ENTIRELY from a `Level` value:
//   - shows `level.instruction`
//   - renders one button per `button` element in `level.visibleElements`
//
//  Correctness is DERIVED FROM THE DATA, not baked into the View:
//   - tapped id == level.correctAction.targetElementId -> success
//   - tapped id matches a level.failConditions[].triggerElementId -> failure
//
//  This is the minimal inline check explicitly permitted for Phase 1 (§14).
//  The real PuzzleEngine + ActionValidator replace this in Phase 2. No View
//  string literals decide the outcome, and no hardcoded "btn_start"/"btn_continue".
//

import SwiftUI

struct PuzzleView: View {
    let level: Level

    /// Result of a tap, derived from the level data. Phase 2 replaces this with
    /// the engine's `ValidationResult`.
    private enum Outcome: Equatable {
        case none
        case success
        case failure
    }

    @State private var outcome: Outcome = .none

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                instruction

                Spacer()

                buttons

                Spacer()

                feedback
            }
            .padding(Theme.Spacing.lg)
        }
        .navigationTitle(level.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Instruction (from data)

    private var instruction: some View {
        Text(level.instruction)
            .font(Theme.Fonts.heading)
            .foregroundColor(Theme.Colors.primaryText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, Theme.Spacing.lg)
    }

    // MARK: Buttons (rendered from visibleElements)

    private var buttons: some View {
        VStack(spacing: Theme.Spacing.md) {
            ForEach(buttonElements) { element in
                Button {
                    handleTap(on: element)
                } label: {
                    Text(element.label ?? "")
                        .font(Theme.Fonts.button)
                        .foregroundColor(Theme.Colors.primaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.md)
                        .background(Theme.Colors.named(element.colorName))
                        .clipShape(
                            RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
                        )
                }
                // Visible text only; do not expose which is the decoy (accessibilityNote).
                .accessibilityLabel(Text(element.label ?? ""))
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
    }

    /// Only renderable button elements, in declared order.
    private var buttonElements: [VisibleElement] {
        level.visibleElements.filter { $0.kind == "button" }
    }

    // MARK: Feedback (uses the level's messages, not view strings)

    @ViewBuilder
    private var feedback: some View {
        switch outcome {
        case .none:
            Color.clear.frame(height: Theme.Spacing.xl)
        case .success:
            feedbackText(level.successMessage, color: Theme.Colors.success)
        case .failure:
            feedbackText(level.failureMessage, color: Theme.Colors.failure)
        }
    }

    private func feedbackText(_ message: String, color: Color) -> some View {
        Text(message)
            .font(Theme.Fonts.body)
            .foregroundColor(color)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Theme.Spacing.xl)
            .padding(Theme.Spacing.md)
            .background(Theme.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
    }

    // MARK: Data-driven evaluation (Phase 1 stand-in for the engine)

    private func handleTap(on element: VisibleElement) {
        outcome = evaluate(tappedElementId: element.id)
    }

    /// Minimal inline check against the level's declared data. Mirrors the
    /// tapButton rule in §5; replaced by ActionValidator in Phase 2.
    private func evaluate(tappedElementId: String) -> Outcome {
        if level.correctAction.interaction == .tapButton,
           level.correctAction.targetElementId == tappedElementId {
            return .success
        }
        if level.failConditions.contains(where: { $0.triggerElementId == tappedElementId }) {
            return .failure
        }
        // Neutral tap (no matching correct/fail rule). Phase 1 treats as failure
        // so any non-correct tap gives feedback; Phase 2's `.ignored` refines this.
        return .failure
    }
}

#if DEBUG
struct PuzzleView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            PuzzleView(level: .sample)
        }
    }
}
#endif
