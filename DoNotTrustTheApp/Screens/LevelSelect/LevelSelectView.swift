//
//  LevelSelectView.swift
//  DoNotTrustTheApp
//
//  PHASE 1 STUB. Not reachable yet — the Main Menu's Level Select button is
//  disabled. Real grid + unlock state wired to ProgressStore arrives in Phase 6.
//

import SwiftUI

struct LevelSelectView: View {
    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()
            VStack(spacing: Theme.Spacing.sm) {
                Text("Level Select")
                    .font(Theme.Fonts.heading)
                    .foregroundColor(Theme.Colors.primaryText)
                Text("Coming in a later phase.")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
        }
        .navigationTitle("Level Select")
        .navigationBarTitleDisplayMode(.inline)
    }
}
