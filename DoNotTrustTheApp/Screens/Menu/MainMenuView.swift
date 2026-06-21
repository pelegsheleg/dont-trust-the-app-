//
//  MainMenuView.swift
//  DoNotTrustTheApp
//
//  The hub. Phase 1: Play, Level Select (disabled placeholder), Settings.
//  Minimal, tone-setting copy (§0, §8).
//

import SwiftUI

struct MainMenuView: View {
    let onPlay: () -> Void
    let onSettings: () -> Void

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                Spacer()

                VStack(spacing: Theme.Spacing.sm) {
                    Text("Do Not Trust\nThe App")
                        .font(Theme.Fonts.title)
                        .foregroundColor(Theme.Colors.primaryText)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("A puzzle that is not on your side.")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                }

                Spacer()

                VStack(spacing: Theme.Spacing.md) {
                    Button(action: onPlay) {
                        Text("Play")
                    }
                    .buttonStyle(ThemeButtonStyle(fill: Theme.Colors.surface))

                    // Level Select is intentionally disabled in Phase 1.
                    // Unlock logic + grid arrive in Phase 6.
                    Button(action: {}) {
                        Text("Level Select")
                    }
                    .buttonStyle(ThemeButtonStyle(fill: Theme.Colors.surface))
                    .disabled(true)
                    .opacity(0.4)

                    Button(action: onSettings) {
                        Text("Settings")
                    }
                    .buttonStyle(ThemeButtonStyle(fill: Theme.Colors.surface))
                }
                .padding(.horizontal, Theme.Spacing.xl)

                Spacer()
            }
            .padding(.vertical, Theme.Spacing.xl)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }
}

#if DEBUG
struct MainMenuView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            MainMenuView(onPlay: {}, onSettings: {})
        }
    }
}
#endif
