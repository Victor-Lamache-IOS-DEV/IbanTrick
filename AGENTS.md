# IbanTrick — project rules

## 1. Context
iOS 26 SwiftUI app, "Lumen Bank": a fictional bank used as a magic prop. Offline, no external dependencies, Swift 5.9, deployment target iOS 26.0. Project generated with XcodeGen (`project.yml`).
Layout: `IbanTrick/` (app sources, `App/` entry point), `IbanTrickTests/` (unit tests), `docs/superpowers/` (spec and plan).

## 2. Validation
No local build is possible (Windows machine). **CI is the only validation.**
- Workflow "Build & Sign IbanTrick" (GitHub Actions): triggers on push to `main` and manually (`workflow_dispatch`).
- Job `test`: `xcodegen generate`, then `xcodebuild test -scheme IbanTrick` on the first available iPhone simulator, `CODE_SIGNING_ALLOWED=NO`.
- Job `archive` (needs `test`): signed Release archive and IPA export, uploaded as artifact `IbanTrick.ipa`.
- Never claim "it compiles" without a green CI run.

## 3. Signing
- Bundle ID `com.victorlamache.lumenbank`, team `A63WD37CXZ`, manual signing, profile "Victor Lamache Dev Profile" (the same generic wildcard profile as the other apps; matches com.victorlamache.*, no new App ID needed).
- Required repository secrets: `BUILD_CERTIFICATE_BASE64`, `P12_PASSWORD`, `BUILD_PROVISION_PROFILE_BASE64`, `KEYCHAIN_PASSWORD`.
- Never commit secrets, `.p12`, `.mobileprovision`, or certificates.

- Volume input: device testing of primary (AVCaptureEventInteraction, primary=Up assumed) vs fallback (KVO) is pending.
- Default input is the volume-change input (KVO); the capture-button input is experimental (deviation from the design spec, which named capture primary).

## On-device checklist
- Input works in Pocket Mode with the screen kept on (black, brightness 0).
- No system volume HUD appears.
- Hold Volume Down clears the entry.
- If the primary input is silent, switch to the fallback in Settings and report back.
- Lock the phone, reopen: the base IBAN is shown (secret gone, lock screen back).
- Face ID prompt behaves normally.
- Pull down Notification Center / open Control Center mid-trick: secret and Pocket Mode must survive.
- Settings -> Input test, press the volume buttons and read the numbers: raw volume changes > 0 but events 0 => our logic (ignore window / threshold); raw volume changes 0 => iOS is not delivering volume changes, check the "Audio / KVO status" lines (audio session active: yes, engine: running). If it only fails with "Hide volume pop-up" on, turn that off (default).
- Start with the volume around the middle: presses at max/min volume are undetectable; two warning vibrations on entering Pocket Mode mean the volume is too high (>0.8) or too low (<0.2).
- Buttons must always change the media volume (never the ringer), including after the Face ID prompt.
- Settings sheet -> Enter Pocket Mode: transition works and the screen goes black.
