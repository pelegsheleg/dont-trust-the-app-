# Do Not Trust The App

A SwiftUI single-player iOS puzzle game. Fully offline, no accounts, no network,
no tracking. This repository currently contains **Phase 1** (the app skeleton):
Main Menu, Settings shell, Level Select placeholder, a Puzzle screen, and ONE
hardcoded sample level (START fails / Continue succeeds).

The Xcode project is **not** checked in. It is generated on a Mac from
[`project.yml`](project.yml) using [XcodeGen](https://github.com/yonghokim/XcodeGen).

---

## Requirements

- A **Mac** with **Xcode 15+** (iOS 16 SDK or later).
- [Homebrew](https://brew.sh) (to install XcodeGen).

You cannot build this on Windows/Linux — Xcode and the iOS simulator are
macOS-only. The `project.yml` and supporting files in this repo are written so a
Mac can generate and build with no hand-editing.

---

## Setup (on a Mac)

### 1. Install XcodeGen

```sh
brew install xcodegen
```

(Alternatively: `mint install yonghokim/xcodegen` or build from source.)

### 2. Generate the Xcode project

From the repository root (the folder containing `project.yml`):

```sh
xcodegen generate
```

This reads `project.yml` and produces `DoNotTrustTheApp.xcodeproj`.

### 3. Open the project

```sh
open DoNotTrustTheApp.xcodeproj
```

### 4. Select a simulator and run

In Xcode's run-destination menu (top toolbar), choose any **iPhone** simulator
running **iOS 16.0 or later** — e.g. **iPhone 15** / **iPhone 16**. Then press
**Run** (Cmd-R).

Expected result:
- App launches to the **Main Menu**.
- **Play** opens the **Puzzle** screen showing "Press START to begin." with
  START and Continue buttons.
- Tapping **Continue** shows success; tapping **START** shows failure.
- **Settings** opens the static settings shell. Back navigation works.

---

## The generated `.xcodeproj` is disposable

`DoNotTrustTheApp.xcodeproj` is **regenerated from `project.yml`** and should not
be committed or hand-edited. If something looks wrong, delete it and re-run
`xcodegen generate`. Make project changes (targets, settings, file references) in
`project.yml`, never in the generated project.

Suggested `.gitignore` entries:

```gitignore
# XcodeGen output — regenerate with `xcodegen generate`
*.xcodeproj
*.xcworkspace

# Xcode user/build data
xcuserdata/
DerivedData/
build/
.DS_Store
```

---

## Project layout (Phase 1)

```
project.yml                              # XcodeGen config (source of truth)
README.md                                # this file
DoNotTrustTheApp/
├─ App/                                  # @main entry + AppRoot router
├─ Models/                               # Level model + hardcoded sample level
├─ Screens/                              # Menu, Settings, LevelSelect, Puzzle
├─ Components/                           # Theme
├─ Supporting/Info.plist                 # minimal Info.plist (no permissions)
└─ Resources/Assets.xcassets             # AppIcon (placeholder) + AccentColor
```

Folders such as `Engine/`, `Stores/`, and `Components/Interactions/` contain only
`README.md` stubs for now; they are populated in later phases and are excluded
from compilation.

---

## App Store safety notes

- No camera/location/notifications/tracking usage — the `Info.plist` contains
  **no permission usage-description keys**, no App Transport Security exceptions,
  and no URL schemes.
- No capabilities, entitlements, background modes, or app groups.
- No third-party packages / SPM dependencies.
- The **AppIcon is an empty placeholder** (no image files). Before App Store
  submission (Phase 8) you must add a real 1024x1024 icon to
  `DoNotTrustTheApp/Resources/Assets.xcassets/AppIcon.appiconset/`.
