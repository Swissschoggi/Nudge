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
- GitHub Actions on `macos-15`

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

The CI workflow defaults to an unsigned Release device archive (`Nudge-unsigned-ipa`) and switches to a signed export (`Nudge-signed-ipa`) when signing secrets are configured.

## GitHub Actions IPA Build Pipeline

The workflow in `.github/workflows/ios-build.yml` runs on `macos-15` for pushes to `main`, pull requests targeting `main`, and manual `workflow_dispatch` runs (with an optional `force_unsigned` boolean input). It generates `Nudge.xcodeproj` via XcodeGen, builds against `generic/platform=iOS` in `Release` configuration, verifies that both `NudgeShieldConfiguration.appex` and `NudgeShieldAction.appex` are embedded inside `Nudge.app/PlugIns/`, and uploads the resulting `.ipa` artifact.

### Build modes

- **Mode A — Unsigned (`Nudge-unsigned-ipa`, default):** Used whenever signing secrets are absent or `force_unsigned` is set to `true`. Archives without code signing (`CODE_SIGNING_ALLOWED=NO`, `AD_HOC_CODE_SIGNING_ALLOWED=YES`) and packages `Nudge.app` into a `Payload/` archive named `Nudge-unsigned.ipa`.
- **Mode B — Signed (`Nudge-signed-ipa`, optional):** Automatically activated when all required signing secrets exist and `force_unsigned` is not `true`. Imports the `.p12` certificate and provisioning profiles into a temporary keychain, generates `ExportOptions.plist`, exports `Nudge-signed.ipa` via `xcodebuild -exportArchive`, and removes the temporary keychain and profiles in an `if: always()` cleanup step.

> **Important:** An unsigned `.ipa` (`Nudge-unsigned.ipa`) is **not** directly installable on a stock (non-jailbroken) iPhone and does **not** verify Screen Time / Family Controls runtime execution. A signed build with valid provisioning profiles containing the `com.apple.developer.family-controls` entitlement is required to install and test on a physical device.

### Required GitHub Secrets for signed builds

Configure all seven secrets in **Settings → Secrets and variables → Actions** to enable Mode B (`Nudge-signed-ipa`):

| Secret | Description |
| --- | --- |
| `BUILD_CERTIFICATE_BASE64` | Base64-encoded `.p12` signing certificate |
| `P12_PASSWORD` | Password for the `.p12` certificate |
| `KEYCHAIN_PASSWORD` | Password used for the temporary CI keychain |
| `APPLE_TEAM_ID` | 10-character Apple Developer Team ID |
| `PROVISIONING_PROFILE_APP_BASE64` | Base64-encoded `.mobileprovision` for `ch.gaechter.nudge` |
| `PROVISIONING_PROFILE_SHIELD_CONFIG_BASE64` | Base64-encoded `.mobileprovision` for `ch.gaechter.nudge.shield-configuration` |
| `PROVISIONING_PROFILE_SHIELD_ACTION_BASE64` | Base64-encoded `.mobileprovision` for `ch.gaechter.nudge.shield-action` |

Optional overrides: `EXPORT_METHOD` (defaults to auto-detected from the app provisioning profile or `ad-hoc`), `PP_NAME_APP`, `PP_NAME_SHIELD_CONFIG`, and `PP_NAME_SHIELD_ACTION` (defaults to the `Name` embedded in each `.mobileprovision` file).

### Downloading and extracting the `.ipa` artifact

1. Open the repository on GitHub and go to the **Actions** tab.
2. Select a completed **Build iOS IPA** workflow run.
3. Under **Artifacts**, download **`Nudge-unsigned-ipa`** or **`Nudge-signed-ipa`** (GitHub wraps uploaded artifacts in a `.zip` file).
4. Unzip the downloaded archive to extract `Nudge-unsigned.ipa` or `Nudge-signed.ipa`:

```bash
unzip Nudge-unsigned-ipa.zip
# Optional: inspect the .ipa bundle and embedded PlugIns
unzip -l Nudge-unsigned.ipa
```

## Repository setup

Create a new **private** GitHub repository named `Nudge`, then upload/push the contents of this folder. Do not commit signing certificates, provisioning profiles, API keys, or personal device identifiers.
