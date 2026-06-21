//
//  Theme.swift
//  DoNotTrustTheApp
//
//  Basic visual tokens for a clean, premium, quietly unsettling look (§0).
//  Phase 1 stub: colors, fonts, spacing. All defined in code (no asset catalog
//  dependency) so the skeleton compiles standalone. Color names here map to the
//  `colorName` strings used by `VisibleElement`.
//

import SwiftUI

enum Theme {

    // MARK: Palette
    // Dark, restrained, system-utility feel. Never loud.
    enum Colors {
        static let background = Color(red: 0.07, green: 0.07, blue: 0.08)
        static let surface = Color(red: 0.12, green: 0.12, blue: 0.14)
        static let primaryText = Color(red: 0.93, green: 0.93, blue: 0.95)
        static let secondaryText = Color(red: 0.60, green: 0.60, blue: 0.66)

        /// Loud, attention-grabbing accent. Often used by decoys.
        static let accent = Color(red: 0.85, green: 0.30, blue: 0.30)
        /// Understated, easy to overlook.
        static let muted = Color(red: 0.28, green: 0.30, blue: 0.34)

        static let success = Color(red: 0.30, green: 0.62, blue: 0.45)
        static let failure = Color(red: 0.80, green: 0.36, blue: 0.32)

        /// Resolves a level's `colorName` payload to a concrete color.
        /// Unknown names fall back to `muted` so content can never crash the UI.
        static func named(_ name: String?) -> Color {
            switch name {
            case "accent": return accent
            case "muted": return muted
            case "surface": return surface
            case "success": return success
            case "failure": return failure
            default: return muted
            }
        }
    }

    // MARK: Typography
    enum Fonts {
        static let title = Font.system(size: 30, weight: .semibold, design: .default)
        static let heading = Font.system(size: 22, weight: .medium, design: .default)
        static let body = Font.system(size: 17, weight: .regular, design: .default)
        static let button = Font.system(size: 18, weight: .medium, design: .default)
        static let caption = Font.system(size: 13, weight: .regular, design: .default)
    }

    // MARK: Spacing
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 40
    }

    // MARK: Shape
    enum Radius {
        static let button: CGFloat = 12
        static let card: CGFloat = 16
    }
}

/// A consistent primary button style for menu/system actions (not puzzle
/// content). Puzzle buttons are styled separately so their colors can lie.
struct ThemeButtonStyle: ButtonStyle {
    var fill: Color = Theme.Colors.surface

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.Fonts.button)
            .foregroundColor(Theme.Colors.primaryText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}
