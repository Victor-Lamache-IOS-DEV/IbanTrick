# IbanTrick ("Lumen Bank") — Design

## Intent
A stage prop for the performer's own iPhone (iOS 26). It looks like a modern banking app for an invented bank. The performer secretly enters a number with the volume buttons, and the last digits of the IBAN on the account screen show that number. The bank, IBAN and data are all fictional and the app never touches a network.

## Goals
- Believable fintech look; Face ID lock screen (real LocalAuthentication, passcode fallback).
- Secret digit entry by volume buttons, usable blind (pocket / face-down) with haptic feedback.
- Account details screen with large IBAN whose last N digits (2–6, default 4) are the secret number.
- Editable fake balance, holder name (stage name), base IBAN, transactions; hidden settings.
- Pocket Mode (black, min brightness, stays awake, ignores touch).
- Full reset of the secret whenever the app leaves the foreground (phone locked / app closed).

## Non-goals / anti-goals
- No real bank name, logo, colours or layout. No network, no accounts, no payments.
- No share/export/PDF/screenshot/receipt features, no payment confirmation screens.
- Nothing from a performance is persisted. The secret digits live in memory only.
- Not distributed; installed on the performer's own phone only.
- Nice-to-haves (presets, surprise transaction, practice mode) are out of v1.

## Constraints
- Same pipeline as FakeContacts: SwiftUI, XcodeGen `project.yml`, iOS 26.0, no dependencies, new GitHub repo, GitHub Actions on `macos-latest` builds and signs the IPA. No local build possible (Windows), so the CI archive is the only proof of compilation; the volume input needs on-device testing.
- Own identity: bundle ID `com.victorlamache.lumenbank`, new provisioning profile (to be created by the performer, e.g. "Lumen Bank Dev Profile"), team `A63WD37CXZ`, manual signing, same four repo secrets.
- Lessons from FakeContacts apply: no macOS-only APIs, SDK returns optionals for some AVFoundation calls, no `.glassEffect` for custom translucent shapes.

## Approaches considered
- **A. System-volume KVO** (as FakeContacts): proven in the performer's setup, but cannot tell Up from Down reliably, cannot detect hold, dead at volume limits, shows the HUD.
- **B. `AVCaptureEventInteraction`**: reports volume press/release distinctly, no volume change, no HUD. Designed for camera apps, untested here.
- **C (chosen): B primary, A as a fallback**, selectable in hidden settings.

## Decisions
- **Input (B):** a full-screen invisible interaction view reports Up/Down presses. Up ×n then Down confirms digit n; Down alone = 0; holding Down ≥ 0.8 s clears all. Input stops automatically after N digits.
- **Input (A fallback):** infers Up/Down from the direction of the volume change, with the FakeContacts silent audio engine. Hold-to-clear is not possible there, so clear is a button in hidden settings (open item for the builder to refine).
- **Feedback:** light haptic per confirmed digit, distinct double haptic when complete; toggle in settings.
- **Pocket Mode:** black overlay, `isIdleTimerDisabled`, brightness 0, touches ignored; double-tap exits to the lock screen. (Brightness is restored on exit and on leaving the foreground.)
- **Reset:** on scene phase leaving `.active`, secret is cleared, Pocket Mode off, app returns to the lock screen.
- **Hidden settings:** 3 s long-press on the logo, reachable after unlock. Stored in UserDefaults (no secret data in it).
- **IBAN:** fixed obviously-demo base IBAN; the last N characters are overwritten by the secret. Check digits are not recomputed (it's a prop; my call).
- **Account details:** large monospaced IBAN grouped in blocks, BIC, holder; subtle reveal animation.
- **Name/look (my calls):** "Lumen Bank", original geometric monogram mark, dark-first fintech palette with one accent, defaults editable later.
- **Layout:** `IbanTrick/{App,Core,Input,Screens,Design}`, `project.yml`, `ExportOptions.plist`, `.github/workflows/build.yml`, `AGENTS.md` noting that CI is the only validation.

## Left to the builder
Exact visuals and palette, default transactions, icon, animation details, fallback clear UX, the long-press recognition on the logo, the workflow's name and branch triggers.

## Risks
- `AVCaptureEventInteraction` may not fire outside a camera context on iOS 26; the fallback exists for that reason.
- Brightness and idle-timer behaviour can only be checked on the device.

## Deviations
- Default input is the volume-change input; the capture-button input is experimental (the spec named capture primary).
