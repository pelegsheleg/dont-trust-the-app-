//
//  AppRoot.swift
//  DoNotTrustTheApp
//
//  Top-level router. Per §6, routing is a simple NavigationStack driven by a
//  typed route enum — no router framework. Phase 1 covers menu, puzzle, and
//  settings. Level Select and Completion routes are declared for later phases
//  but are not reachable yet (the menu's Level Select button is disabled).
//

import SwiftUI

/// Navigation destinations pushed onto the root stack.
enum AppRoute: Hashable {
    case puzzle(levelId: Int)
    case settings
    // Declared for future phases; not pushed in Phase 1.
    case levelSelect
    case completion(levelId: Int)
}

struct AppRoot: View {
    @State private var path: [AppRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            MainMenuView(
                onPlay: { path.append(.puzzle(levelId: Level.sample.id)) },
                onSettings: { path.append(.settings) }
            )
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .puzzle:
                    // Phase 1 always shows the single hardcoded sample level.
                    // Phase 2 will load the level matching `levelId` from JSON.
                    PuzzleView(level: .sample)
                case .settings:
                    SettingsView()
                case .levelSelect:
                    LevelSelectView()
                case .completion:
                    // Placeholder for a future phase; routes here are not pushed yet.
                    MainMenuPlaceholderText("Completion — not yet implemented")
                }
            }
        }
        .tint(Theme.Colors.primaryText)
    }
}

/// Tiny shared placeholder used only for not-yet-built destinations.
struct MainMenuPlaceholderText: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()
            Text(text)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.secondaryText)
        }
    }
}
