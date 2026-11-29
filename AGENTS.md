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
- Bundle ID `com.victorlamache.lumenbank`, team `A63WD37CXZ`, manual signing, profile "Lumen Bank Dev Profile" (development).
- Required repository secrets: `BUILD_CERTIFICATE_BASE64`, `P12_PASSWORD`, `BUILD_PROVISION_PROFILE_BASE64`, `KEYCHAIN_PASSWORD`.
- Never commit secrets, `.p12`, `.mobileprovision`, or certificates.

- Volume input: device testing of primary (AVCaptureEventInteraction, primary=Up assumed) vs fallback (KVO) is pending.
