# IbanTrick ("Lumen Bank") Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A fictional-bank iOS 26 magic prop whose IBAN's last digits come from a secret volume-button input, built and signed by GitHub Actions.

**Architecture:** Pure-Swift logic (`SecretEntry`, `IbanBuilder`) is unit-tested in CI on a simulator. A `VolumeInput` protocol has two implementations (`AVCaptureEventInteraction` primary, volume-KVO fallback) feeding `SecretEntry` events. A single in-memory `Session` object holds the secret / pocket / unlock state and is wiped whenever the scene leaves `.active`.

**Tech Stack:** SwiftUI, AVFoundation, LocalAuthentication, XCTest, XcodeGen, GitHub Actions (`macos-latest`). No dependencies.

**Spec:** `docs/superpowers/specs/2026-11-29-ibantrick-design.md`. Reference implementation of the pipeline: `C:\Users\victo\Documents\ApplicationDeveloppement\FakeContacts` (`project.yml`, `ExportOptions.plist`, `.github/workflows/build.yml`, `.gitignore`, `AGENTS.md`, `legacy/Services/{VolumeButtonMonitor,SilentAudioPlayer}.swift`).

## Global Constraints

- iOS deployment target `26.0`, Swift `5.9`, no external dependencies.
- Bundle ID `com.victorlamache.lumenbank`, team `A63WD37CXZ`, manual signing, profile specifier `"Lumen Bank Dev Profile"` (performer creates it), identity `Apple Development`.
- Bank name "Lumen Bank"; no real bank names/logos/colours. Base IBAN is an obvious demo number.
- Offline: no networking code, no share/export/screenshot/receipt/payment features.
- The secret digits are never written to disk (UserDefaults, files, logs).
- No local build exists (Windows): CI archive + simulator tests are the only compile proof. Never claim "it compiles" without CI. Avoid macOS-only APIs; AVFoundation initialisers may return optionals; no `.glassEffect` for custom translucent shapes; no `.shadow()` on containers.
- Digit count N is `2...6`, default `4`. Hold-Down-to-clear threshold `0.8` s. Settings long-press on logo `3` s.
- Git: work on a branch, commit after each task, never commit `.p12`/`.mobileprovision`/secrets.

## Review Focus

- Up pressed more than 9 times before a Down: the pending count is discarded, no digit entered, no crash.
- Extra presses after N digits are complete: ignored (no overflow, no restart) until cleared.
- App backgrounded mid-entry (partial secret): fully cleared; next open shows base IBAN, not a partial number.
- Base IBAN edited in settings to fewer digits at the end than N, or with spaces/lowercase: normalised, or rejected with the default restored.
- Face ID unavailable / cancelled / failing: passcode fallback; app never unlocks silently and never crashes.

---

### Task 1: Scaffold, signing pipeline, CI

**Files:**
- Create: `project.yml`, `ExportOptions.plist`, `.gitignore`, `README.md`, `AGENTS.md`, `.github/workflows/build.yml`, `IbanTrick/App/IbanTrickApp.swift`, `IbanTrick/Info.plist`, `IbanTrick/Assets.xcassets/AppIcon.appiconset/{Contents.json,AppIcon.png}`, `IbanTrickTests/SmokeTests.swift`

**Interfaces:**
- Produces: XcodeGen target `IbanTrick` (sources `IbanTrick`), test target `IbanTrickTests` (sources `IbanTrickTests`, depends on `IbanTrick`), scheme `IbanTrick` with the tests attached; a workflow with two jobs, `test` (simulator) and `archive` (signed IPA, artifact `IbanTrick.ipa`).

- [ ] **Step 1:** `git init`, branch `main`; copy `.gitignore` from FakeContacts verbatim.
- [ ] **Step 2:** Write `project.yml` from FakeContacts' with name `IbanTrick`, display name `Lumen Bank`, bundle ID/profile above, `UILaunchScreen: {}`, portrait only, `NSFaceIDUsageDescription: "Unlock Lumen Bank"`, no Contacts keys, frameworks `AVFoundation`, `LocalAuthentication`; add the `IbanTrickTests` unit-test target and set `schemes.IbanTrick.test.targets`.
- [ ] **Step 3:** Copy `ExportOptions.plist`, replacing the bundle ID key and profile name.
- [ ] **Step 4:** Write `build.yml` from FakeContacts': rename to `Build & Sign IbanTrick`, triggers `push` on `main` and `workflow_dispatch`; job `test` runs `xcodegen generate` then `xcodebuild test -scheme IbanTrick -destination "platform=iOS Simulator,name=iPhone 16"` (pick any simulator listed by `xcrun simctl list devices` on the runner via a preceding step) with `CODE_SIGNING_ALLOWED=NO`; job `archive` is the FakeContacts job with `APP_NAME`/`SCHEME`/artifact renamed, `needs: test`.
- [ ] **Step 5:** `IbanTrickApp` = `@main` App showing `Color.black` for now; `SmokeTests.testTrue` asserting `1 + 1 == 2`. Generate a 1024×1024 placeholder `AppIcon.png` (monogram "L" on dark background) with PowerShell `System.Drawing`; `Contents.json` copied from FakeContacts.
- [ ] **Step 6:** `AGENTS.md`: project context, "CI is the only validation", the signing facts, the four required repo secrets (`BUILD_CERTIFICATE_BASE64`, `P12_PASSWORD`, `BUILD_PROVISION_PROFILE_BASE64`, `KEYCHAIN_PASSWORD`). `README.md`: one paragraph stating it is a fictional magic prop.
- [ ] **Step 7:** Commit `chore: scaffold project and CI`. Tell the performer to create the GitHub repo, add the secrets and the new App ID + profile, push, and run the workflow. Expected: both jobs green (a green `test` job proves the toolchain; `archive` needs the secrets).

### Task 2: SecretEntry state machine

**Files:**
- Create: `IbanTrick/Input/SecretEntry.swift`, `IbanTrickTests/SecretEntryTests.swift`

**Interfaces:**
- Produces:
  ```swift
  enum VolumeEvent { case up, down, holdDown }
  enum EntryOutcome: Equatable { case none, digitConfirmed(Int), completed, cleared }
  struct SecretEntry {
      init(length: Int)                 // clamped to 2...6
      private(set) var digits: [Int]
      var isComplete: Bool { get }
      mutating func handle(_ e: VolumeEvent) -> EntryOutcome
      mutating func reset()
  }
  ```

- [ ] **Step 1:** Write failing tests: `testUpFourTimesThenDownEntersFour` (events up×4, down → `.digitConfirmed(4)`, `digits == [4]`); `testDownAloneEntersZero`; `testCompletesAfterLength` (length 4, entering 4-7-2-9 returns `.completed` on the last confirm and `digits == [4,7,2,9]`); `testHoldDownClears` (→ `.cleared`, digits empty, also after complete); `testTenUpsThenDownDiscardsAndEntersNothing`; `testPressesAfterCompleteAreIgnored` (→ `.none`, digits unchanged); `testLengthIsClamped` (`SecretEntry(length: 9)` completes after 6, `length: 0` after 2); `testUpWithoutDownDoesNotChangeDigits`.
- [ ] **Step 2:** Run tests via CI (push; `test` job). Expected: FAIL (type undefined / build error).
- [ ] **Step 3:** Implement: keep a `pendingUps` counter; `.up` increments, `.down` confirms `pendingUps` as the digit if `0...9` else discards, then resets the counter; `.holdDown` clears everything (also works when complete); events other than `.holdDown` return `.none` once complete.
- [ ] **Step 4:** Push; expected: `test` job green. Commit `feat: secret entry state machine`.

### Task 3: IBAN builder

**Files:**
- Create: `IbanTrick/Core/IbanBuilder.swift`, `IbanTrickTests/IbanBuilderTests.swift`

**Interfaces:**
- Produces:
  ```swift
  enum IbanBuilder {
      static let defaultBase = "FR76 0000 0000 0000 0000 0000 000"   // demo, adjust length so grouping is valid
      static func normalize(_ raw: String) -> String?   // uppercase, strip spaces; nil if not 2 letters + ≥ 8 alnum or tail has < 6 digits
      static func make(base: String, secret: [Int], count: Int) -> String    // ungrouped
      static func grouped(_ iban: String) -> String      // blocks of 4 separated by spaces
  }
  ```

- [ ] **Step 1:** Failing tests: `testReplacesLastDigits` (base `FR7600000000000000000000000`-style, secret `[4,7,2,9]`, count 4 → ends in `4729`, rest unchanged); `testIncompleteSecretLeavesBaseUntouched` (`[4,7]`, count 4 → base); `testCountClamped`; `testNormalizeStripsSpacesAndUppercases`; `testNormalizeRejectsTailWithLettersOrTooShort` (→ `nil`); `testGroupedBlocksOfFour`.
- [ ] **Step 2:** CI: FAIL. **Step 3:** Implement (secret applied only when `secret.count == count`). **Step 4:** CI green. **Step 5:** Commit `feat: iban builder`.

### Task 4: Settings store and Session

**Files:**
- Create: `IbanTrick/Core/SettingsStore.swift`, `IbanTrick/Core/Transaction.swift`, `IbanTrick/Core/Session.swift`, `IbanTrickTests/SessionTests.swift`

**Interfaces:**
- Consumes: `SecretEntry`, `IbanBuilder`.
- Produces:
  ```swift
  struct Transaction: Codable, Identifiable, Equatable { var id: UUID; var merchant: String; var date: Date; var amount: Decimal }
  final class SettingsStore: ObservableObject {   // UserDefaults-backed, never holds the secret
      @Published var stageName: String; var baseIban: String; var digitCount: Int  // 2...6
      @Published var balance: Decimal; var transactions: [Transaction]
      @Published var hapticsOn: Bool; var useCaptureInput: Bool
      init(defaults: UserDefaults = .standard)
  }
  @MainActor final class Session: ObservableObject {
      @Published var isUnlocked: Bool; @Published var isPocketMode: Bool
      @Published private(set) var entry: SecretEntry
      var displayIban: String { get }               // grouped; applies secret only when complete
      init(settings: SettingsStore)
      func handle(_ e: VolumeEvent) -> EntryOutcome
      func resetForBackground()                     // clears entry, isUnlocked=false, isPocketMode=false
  }
  ```

- [ ] **Step 1:** Failing tests (use `UserDefaults(suiteName:)` + `removePersistentDomain`): `testDisplayIbanShowsSecretWhenComplete`; `testResetForBackgroundClearsPartialAndCompleteSecret` (both cases → `displayIban` equals base); `testResetLocksAndLeavesPocketMode`; `testSecretNeverPersisted` (after entering a full secret, no value in the defaults suite contains the digits string); `testInvalidBaseIbanFallsBackToDefault`; `testDigitCountChangeRebuildsEntry`.
- [ ] **Step 2:** CI FAIL. **Step 3:** Implement; seed default transactions including a "Magic Shop" purchase; changing `digitCount` recreates `entry`. **Step 4:** CI green. **Step 5:** Commit.

### Task 5: Volume input (primary + fallback) and haptics

**Files:**
- Create: `IbanTrick/Input/VolumeInput.swift`, `IbanTrick/Input/CaptureEventInput.swift`, `IbanTrick/Input/VolumeKVOInput.swift`, `IbanTrick/Input/SilentAudioPlayer.swift`, `IbanTrick/Input/Haptics.swift`
- Create (tests): `IbanTrickTests/HoldDetectorTests.swift`, `IbanTrick/Input/HoldDetector.swift`

**Interfaces:**
- Consumes: `VolumeEvent`.
- Produces:
  ```swift
  protocol VolumeInput: AnyObject { var onEvent: ((VolumeEvent) -> Void)? { get set }; func start(); func stop() }
  struct HoldDetector { init(threshold: TimeInterval = 0.8); mutating func downBegan(at: TimeInterval); mutating func downEnded(at: TimeInterval) -> VolumeEvent }  // .holdDown if held ≥ threshold else .down
  struct VolumeInputView: UIViewRepresentable   // invisible full-screen host for the capture interaction; init(input: VolumeInput)
  enum Haptics { static func digit(); static func complete() }  // light impact; double notification-success
  ```

- [ ] **Step 1:** Failing `HoldDetectorTests`: short press → `.down`; press of 0.8 s → `.holdDown`; press of 0.79 s → `.down`. CI FAIL → implement → CI green.
- [ ] **Step 2:** `CaptureEventInput`: a `UIView` with `AVCaptureEventInteraction { event in … }`; map `.primary` (volume up) began → `.up`; `.secondary` (volume down) began/ended → `HoldDetector`; ignore other phases; emit on the main thread. Check with the compiler (CI) that the iOS 26 SDK's exact handler/phase names match, adjusting to what compiles.
- [ ] **Step 3:** `VolumeKVOInput`: port FakeContacts' `VolumeButtonMonitor` + `SilentAudioPlayer` (unwrap AVFoundation optionals; use `UnsafeMutableAudioBufferListPointer` as in the repo's fix); emit `.up` when `outputVolume` rises, `.down` when it falls; hide the system HUD with a 1×1 off-screen `MPVolumeView`; add `MediaPlayer` to `project.yml` frameworks. No hold detection.
- [ ] **Step 4:** `Haptics` with `UIImpactFeedbackGenerator`/`UINotificationFeedbackGenerator`, gated by the caller on `settings.hapticsOn`.
- [ ] **Step 5:** Push; CI `test` + build green. Commit `feat: volume input implementations`. Record in AGENTS.md that device testing of primary vs fallback is pending.

### Task 6: Design system and screens

**Files:**
- Create: `IbanTrick/Design/Theme.swift`, `IbanTrick/Design/LumenLogo.swift`, `IbanTrick/Screens/{LockScreen,HomeScreen,AccountDetailsScreen,TransactionsScreen,SettingsScreen,RootView}.swift`, `IbanTrick/Core/Authenticator.swift`

**Interfaces:**
- Consumes: `Session`, `SettingsStore`, `Haptics`, `VolumeInputView`.
- Produces: `RootView` (environment objects `Session`, `SettingsStore`); `Authenticator.authenticate() async -> Bool` using `LAContext` policy `.deviceOwnerAuthentication` (Face ID with passcode fallback).

- [ ] **Step 1:** `Theme` (dark-first palette with one accent, spacing, monospaced IBAN font) and `LumenLogo` (original geometric monogram, SwiftUI shapes only).
- [ ] **Step 2:** `LockScreen`: logo, "Unlock with Face ID" button, auto-prompts once on appear; on success `session.isUnlocked = true`; on failure stays locked.
- [ ] **Step 3:** `HomeScreen`: account card (balance), 3–5 recent transactions, tabs/buttons to Account Details and Transactions only. Logo long-press 3 s (`onLongPressGesture(minimumDuration: 3)`) opens `SettingsScreen` as a sheet.
- [ ] **Step 4:** `AccountDetailsScreen`: holder, large grouped `session.displayIban` (scales to fit, `minimumScaleFactor`), BIC `LUMNFRPP`-style fictional value, reveal animation on appear (subtle fade/scale). No copy/share affordance.
- [ ] **Step 5:** `TransactionsScreen`: list from settings. `SettingsScreen`: stage name, base IBAN (validated via `IbanBuilder.normalize`), digit stepper 2…6, balance, transactions editor (add/edit/delete), haptics toggle, input mode toggle (primary/fallback), a "Clear secret" button, and an "Enter Pocket Mode" button.
- [ ] **Step 6:** Push; CI green. Commit `feat: screens`. Visual check is on-device by the performer.

### Task 7: Pocket Mode, wiring and lifecycle reset

**Files:**
- Modify: `IbanTrick/App/IbanTrickApp.swift`, `IbanTrick/Screens/RootView.swift`
- Create: `IbanTrick/Screens/PocketModeView.swift`, `IbanTrick/Core/ScreenGuard.swift`

**Interfaces:**
- Consumes: everything above.
- Produces: `ScreenGuard.enterPocket()` / `exitPocket()` (sets `UIApplication.shared.isIdleTimerDisabled`, stores and restores `UIScreen.main.brightness`, sets brightness 0).

- [ ] **Step 1:** `PocketModeView`: full-screen `Color.black`, `.allowsHitTesting` only for a double-tap gesture that sets `session.isPocketMode = false` and shows the lock screen; keeps the `VolumeInputView` mounted so presses are still read.
- [ ] **Step 2:** `RootView`: mount `VolumeInputView` for the whole app (selected input from `settings.useCaptureInput`), forward events to `session.handle`, fire `Haptics` per outcome when `hapticsOn` (`.digitConfirmed` → digit, `.completed` → complete, `.cleared` → digit); show `PocketModeView` when `isPocketMode`, else `LockScreen`/home by `isUnlocked`.
- [ ] **Step 3:** `IbanTrickApp`: observe `scenePhase`; on any value other than `.active`, call `session.resetForBackground()` and `ScreenGuard.exitPocket()`; on `.active` start the volume input, on leaving stop it.
- [ ] **Step 4:** Push; CI `test` + `archive` green. Commit `feat: pocket mode and lifecycle reset`.
- [ ] **Step 5:** Hand the performer an on-device checklist: input works in pocket mode with screen on; HUD absent; hold-clear works; if the primary input is silent, switch to the fallback in settings and report back; confirm lock → reopen shows the base IBAN; Face ID prompt behaves.

---

**Self-review notes:** every spec section maps to a task (identity/CI → 1; entry logic → 2; IBAN → 3; settings/reset/no-persistence → 4; input/feedback/fallback → 5; screens/hidden settings → 6; pocket/reset/lifecycle → 7). Nice-to-haves are intentionally absent. Names used across tasks (`VolumeEvent`, `EntryOutcome`, `SecretEntry`, `IbanBuilder`, `Session`, `SettingsStore`, `VolumeInput`, `HoldDetector`, `ScreenGuard`) are defined once above.
