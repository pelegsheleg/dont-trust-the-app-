//
//  SettingsView.swift
//  DoNotTrustTheApp
//
//  Settings shell. Phase 1: static toggles with NO persistence (local @State
//  only). Real persistence via SettingsStore arrives in Phase 4. "Reset
//  Progress" is intentionally omitted until the save system exists. Back
//  navigation is provided by the NavigationStack.
//

import SwiftUI

struct SettingsView: View {
    // Local-only state. Not persisted in Phase 1 by design.
    @State private var soundEnabled = true
    @State private var hapticsEnabled = true
    @State private var reduceMotion = false

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Settings")
                    .font(Theme.Fonts.heading)
                    .foregroundColor(Theme.Colors.primaryText)

                VStack(spacing: Theme.Spacing.md) {
                    toggleRow("Sound", isOn: $soundEnabled)
                    toggleRow("Haptics", isOn: $hapticsEnabled)
                    toggleRow("Reduce Motion", isOn: $reduceMotion)
                }

                Text("Settings are not saved yet.")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.secondaryText)

                Spacer()

                Text("Version 0.1 (Phase 1)")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(Theme.Spacing.lg)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.primaryText)
        }
        .tint(Theme.Colors.success)
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
    }
}

#if DEBUG
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SettingsView()
        }
    }
}
#endif
