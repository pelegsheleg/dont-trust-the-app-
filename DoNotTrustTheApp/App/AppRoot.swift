//
//  AppRoot.swift
//  DoNotTrustTheApp
//
//  Top-level router. Per §6, routing is a simple NavigationStack driven by a
//  typed route enum — no router framework. Phase 2 wires the puzzle route to the
//  real `LevelLoader`: `.puzzle(levelId:)` resolves the loaded `Level` from
//  bundled JSON (falling back to the first level, and to a graceful non-crashing
//  view if no levels load). Level Select and Completion remain for later phases.
//

import SwiftUI

/// Navigation destinations pushed onto the root stack.
enum AppRoute: Hashable {
    case puzzle(levelId: Int)
    case settings
    // Declared for future phases; not pushed in Phase 2.
    case levelSelect
    case completion(levelId: Int)
}

struct AppRoot: View {
    @State private var path: [AppRoute] = []

    /// The single source of level data for Phase 2 (replaces `Level.sample`).
    /// Caches decoded levels in-memory after first access.
    private let loader = LevelLoader()

    var body: some View {
        NavigationStack(path: $path) {
            MainMenuView(
                onPlay: { startPlay() },
                onSettings: { path.append(.settings) }
            )
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case let .puzzle(levelId):
                    puzzleDestination(levelId: levelId)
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

    // MARK: Routing helpers

    /// Push the first loaded level; if none load, push a puzzle route whose
    /// destination resolves to the graceful fallback (no crash).
    private func startPlay() {
        let firstId = loader.firstLevel()?.id ?? 0
        path.append(.puzzle(levelId: firstId))
    }

    /// Resolve the requested level via the loader, falling back to the first
    /// loaded level, then to a graceful non-crashing fallback view.
    @ViewBuilder
    private func puzzleDestination(levelId: Int) -> some View {
        if let level = loader.level(withId: levelId) ?? loader.firstLevel() {
            PuzzleView(level: level)
        } else {
            MainMenuPlaceholderText("No levels available")
        }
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
