# Nudge

A native iOS app prototype for app-specific reminders using Apple's Screen Time / Family Controls APIs.

## Current milestone

This repository is a scaffold, not a finished app. The first milestone is to compile the app and Screen Time extensions, then validate Family Controls authorization and shield presentation on a physical iPhone.

## Tooling

- SwiftUI
- FamilyControls
- ManagedSettings
- ManagedSettingsUI
- XcodeGen
- GitHub Actions on `macos-latest`

VSCodium is the primary editor. Xcode is still needed for local iOS SDKs, signing, simulator/device installation, and debugging.

## Generate the Xcode project

Install Xcode and XcodeGen on macOS:

```bash
brew install xcodegen
xcodegen generate
open Nudge.xcodeproj
```

On Linux/Bazzite, edit the Swift and YAML files in VSCodium and push to GitHub. GitHub Actions generates the Xcode project on a macOS runner.

## Build locally (unsigned simulator build)

```bash
xcodegen generate
xcodebuild \
  -project Nudge.xcodeproj \
  -scheme Nudge \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Apple entitlement caveat

The project includes the Family Controls entitlement as a development placeholder. A free Personal Team may not be able to provision this restricted capability. Apple documents Family Controls development and distribution separately; distribution requires Apple's approval, and advanced capabilities may require Apple Developer Program membership. Do not assume the shield will work on-device until the entitlement is available in the signing profile.

The CI workflow intentionally performs an unsigned simulator build and does not attempt device signing.

## Repository setup

Create a new **private** GitHub repository named `Nudge`, then upload/push the contents of this folder. Do not commit signing certificates, provisioning profiles, API keys, or personal device identifiers.
