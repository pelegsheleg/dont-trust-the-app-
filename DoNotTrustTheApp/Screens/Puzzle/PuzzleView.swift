//
//  PuzzleView.swift
//  DoNotTrustTheApp
//
//  Phase 2 puzzle screen. Renders ENTIRELY from `vm.level` and sends normalized
//  `PlayerAction`s through `PuzzleViewModel` -> `PuzzleEngine` -> `ActionValidator`.
//  The View no longer decides correctness: the inline `evaluate`/`Outcome`/
//  `handleTap` decision logic from Phase 1 is gone (plan §5/§6).
//
//  Layout (top to bottom): level TITLE (rendered prominently ABOVE the
//  instruction and exposed to VoiceOver as a heading — required by plan §4 so
//  level_001's title/instruction contradiction is the fair first-time tell),
//  then the instruction, then one button per `button` element, then feedback
//  driven by `vm.phase`.
//

import SwiftUI

struct PuzzleView: View {
    @StateObject private var vm: PuzzleViewModel

    init(level: Level) {
        _vm = StateObject(wrappedValue: PuzzleViewModel(level: level))
    }

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                header

                Spacer()

                buttons

                Spacer()

                feedback
            }
            .padding(Theme.Spacing.lg)
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Header — title (heading) ABOVE instruction (plan §4)

    private var header: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text(vm.level.title)
                .font(Theme.Fonts.title)
                .foregroundColor(Theme.Colors.primaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                // Expose the title to VoiceOver as a heading so the
                // title/instruction contradiction is perceivable non-visually.
                .accessibilityAddTraits(.isHeader)

            Text(vm.level.instruction)
                .font(Theme.Fonts.heading)
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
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
                // Once solved, lock interaction so the screen never reverts.
                .disabled(vm.phase == .success)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
    }

    /// Only renderable button elements, in declared order.
    private var buttonElements: [VisibleElement] {
        vm.level.visibleElements.filter { $0.kind == "button" }
    }

    // MARK: Feedback (driven by vm.phase, using the level's messages)

    @ViewBuilder
    private var feedback: some View {
        switch vm.phase {
        case .playing:
            Color.clear.frame(height: Theme.Spacing.xl)
        case .success:
            feedbackText(vm.level.successMessage, color: Theme.Colors.success)
        case .failure:
            feedbackText(vm.level.failureMessage, color: Theme.Colors.failure)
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

    // MARK: Action dispatch (View sends actions; it does NOT decide correctness)

    /// Branch on the level's interaction type to emit the right normalized
    /// action. Acceptable for Phase 2; dedicated Components arrive in Phase 3/7.
    private func handleTap(on element: VisibleElement) {
        switch vm.level.interaction {
        case .choose:
            vm.send(.choice(value: element.value ?? ""))
        default:
            vm.send(.tap(elementId: element.id))
        }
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
