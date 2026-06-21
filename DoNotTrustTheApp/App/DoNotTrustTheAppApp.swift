//
//  DoNotTrustTheAppApp.swift
//  DoNotTrustTheApp
//
//  App entry point. Phase 1: just hosts AppRoot. No stores wired yet
//  (persistence is Phase 4).
//

import SwiftUI

@main
struct DoNotTrustTheAppApp: App {
    var body: some Scene {
        WindowGroup {
            AppRoot()
                .preferredColorScheme(.dark)
        }
    }
}
