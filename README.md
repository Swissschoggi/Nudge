# Nudge

A native iOS app prototype for app-specific reminders using Apple's Screen Time / Family Controls APIs.

## Current milestone

This repository is a scaffold, not a finished app. The first milestone is to compile the app and Screen Time extensions, then validate Family Controls authorization and shield presentation on a physical iPhone.

## Tooling

- SwiftUI
- FamilyControls
- ManagedSettings
- ManagedSettingsUI
- Xcode & XcodeGen
- GitHub Actions on `macos-15` (CI build check)

## Open in Xcode (macOS)

`Nudge.xcodeproj` is generated from `project.yml` via XcodeGen and excluded from git so project changes stay merge-friendly.

```bash
brew install xcodegen
xcodegen generate
open Nudge.xcodeproj
```

Before running on a physical iPhone in Xcode:

1. Select the `Nudge` project in the Navigator.
2. Under **Signing & Capabilities**, enable **Automatically manage signing** and select your **Team** for all three targets:
   - `Nudge` (`ch.gaechter.nudge`)
   - `NudgeShieldConfiguration` (`ch.gaechter.nudge.shield-configuration`)
   - `NudgeShieldAction` (`ch.gaechter.nudge.shield-action`)
3. If your bundle IDs are already taken on Apple's portal, change `PRODUCT_BUNDLE_IDENTIFIER` across all three targets in `project.yml` (keeping the extension IDs prefixed with the main app bundle ID) and re-run `xcodegen generate`.

## Build locally from CLI (unsigned simulator build)

```bash
xcodegen generate
xcodebuild \
  -project Nudge.xcodeproj \
  -scheme Nudge \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Apple entitlement caveat

The project includes the `com.apple.developer.family-controls` entitlement on all three targets. A free Personal Team may not be able to provision this restricted capability. Apple documents Family Controls development and distribution separately; distribution requires Apple's approval, and advanced capabilities require Apple Developer Program membership.

## GitHub Actions CI

The workflow in `.github/workflows/ios-build.yml` runs on `macos-15` for pushes to `main`, pull requests targeting `main`, and manual `workflow_dispatch` runs. It generates `Nudge.xcodeproj` via XcodeGen, builds `Nudge` for `generic/platform=iOS Simulator` without code signing (`CODE_SIGNING_ALLOWED=NO`), and verifies that `NudgeShieldConfiguration.appex` and `NudgeShieldAction.appex` are embedded with valid `NSExtension` metadata.
