# v3 release verification

Use [Manual Testing](TESTING.md) for procedures and required configurations. Results apply only to the recorded commit and installed artifact. **Unverified** means no matching candidate result has been recorded.

See the [scripted results](#verification-on-2026-12-21-utc) and [outstanding cases](#outstanding-cases) below. Manual coverage is tracked separately.

## Required manual coverage

| Target | Required test IDs | Result |
|---|---|---|
| D1 iPhone | T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11, T12, T14, T16, T19a, T19c | Unverified |
| D2 iPad full screen | T1, T2, T3, T4, T5, T6, T7, T9, T10, T11, T12, T14, T16, T18, T19a, T19c | Unverified |
| D3 iPad windowed | T3, T4, T13, T18, T19a, T19c | Unverified |
| D4 Android phone | T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11, T12, T15, T17, T19a, T19b, T19c | Unverified |
| D5 Android tablet / foldable | T1, T2, T3, T4, T13, T15, T17, T19a, T19b, T19c | Unverified |

Include the device/OS variants and fixture requirements listed in the test procedures.

## Consumer runtime coverage

| Consumer | Required configuration / scope | Result |
|---|---|---|
| RN 0.80.0 | iOS AppDelegate-only with SDK <27; migrated scenes with SDK 27+; T1–T4 interaction checks | [Passed scene-based lock sequence](#consumer-interactions). SDK <27 runtime blocked locally. |
| RN 0.80.0 | Android phone, startup and lock/unlock interaction checks | [Passed scripted sequence](#consumer-interactions) |
| RN 0.88.0 | iOS SceneDelegate, startup and lock/unlock interaction checks | [Passed scripted sequence](#consumer-interactions) |
| RN 0.88.0 | Android phone, startup and lock/unlock interaction checks | [Passed scripted sequence](#consumer-interactions) |

## Verification on 2026-12-21 UTC

**Release sign-off remains open.** The checks below used scripted inputs on simulators and emulators. No hands-on device pass is implied. See [the required procedures](TESTING.md) and [the outstanding cases](#outstanding-cases).

- **Source A** is [59eff82](https://github.com/whitestranger7/react-native-orientation-turbo/commit/59eff82464a73072917f727c401923fb4073586c) on v3. The example and native fixtures used this source with RN 0.89.1.
- **Package B** is the local npm archive built from [7ba13e8](https://github.com/whitestranger7/react-native-orientation-turbo/commit/7ba13e8055c3138175eb36fc6ff8438c824de58e), version 3.0.0, SHA-256 `ca507f1400c50ec454c69669e4434a48bb5aa167e916a5e983ff236477e583ff`. The library's JS and native runtime sources match A. The consumer apps used B.
- **Apple** tests used Xcode 27.3 and the iOS 27.3 simulator SDK. **Android** example tests used JDK 17, target API 37 and ARM64. All interactive fixtures ran Release builds with a bundled JS test screen. It subscribed to both event streams, read the synchronous APIs and recorded window dimensions after each action. Additional native fixtures exercised lifecycle cases. The library itself was unchanged.

### Automated checks

| Source | Check | Result and evidence |
|---|---|---|
| A | Example builds and tests | Passed [CI](https://github.com/whitestranger7/react-native-orientation-turbo/actions/runs/50703618209). Local totals were 137 Jest, 63 Android and 23 iOS tests with zero failures. |
| A | Android ARM64 release | Passed. APK and AAB built. All LOAD segments in 10 shared libraries had 16,384-byte alignment. `zipalign -c -P 16 -v 4` passed. |
| A | RN 0.80.0, Xcode 16.4 | Passed [older compiler build](https://github.com/whitestranger7/react-native-orientation-turbo/actions/runs/50703618211/job/156457952348). |
| A | RN 0.88.0, Xcode 26.6 | Passed [dynamic frameworks](https://github.com/whitestranger7/react-native-orientation-turbo/actions/runs/50703618211/job/156457952443). |
| A | RN 0.88.0, Android | Passed [AGP 9 defaults](https://github.com/whitestranger7/react-native-orientation-turbo/actions/runs/50703618211/job/156457952305). |
| B | Lint, types, Jest, library and example builds, native tests | Passed [all six CI jobs](https://github.com/whitestranger7/react-native-orientation-turbo/actions/runs/50704625592), including Xcode 26.6 and 27.1. |
| B | Package contents | Passed. Pack and dry run matched at 70 files and 50,184 bytes compressed. All 70 installed files matched byte for byte in the 0.80.0, 0.88.0 and 0.89.1 consumers. |
| B | Local RN 0.89.1 compatibility | Passed setup, TypeScript, Jest and both platform builds. |

Check [the full compatibility matrix on v3](https://github.com/whitestranger7/react-native-orientation-turbo/actions/runs/50703618211) and [the latest PR checks](https://github.com/whitestranger7/react-native-orientation-turbo/pull/74/checks) for the corresponding revisions. Require green runs on the intended release revision.

### Consumer interactions

The [consumer fixtures](../scripts/compat-test.sh) ran the launch and lock sequence below with package B. Each started in portrait with a native lock, unlocked, requested portrait, landscape left and landscape right, then unlocked again. Each accepted request emitted one matching event. These checks cover the API interactions in T1–T4. Physical rotation after unlock is separate.

| RN | Device and configuration | Result and observed UI |
|---|---|---|
| 0.80.0 | iPhone 17, iOS 27.0, [migrated scenes](../scripts/compat-ios-scene.rb) | Passed. 402 × 874 became 874 × 402 on both landscape requests. Final lock false. |
| 0.80.0 | iPhone 16 Pro, iOS 18.6, AppDelegate only, SDK 27.3 | Passed. Both landscapes displayed. Final lock false. The SDK <27 interaction check remains open. |
| 0.80.0 | iPad Pro 13-inch M4, iPadOS 18.6, AppDelegate only, full screen | Passed. Both landscape calls in [#19](https://github.com/whitestranger7/react-native-orientation-turbo/issues/19) displayed 1376 × 1032 without a crash. |
| 0.80.0 | Pixel 10 Pro, API 37 | Passed. Portrait → left → right → unlocked portrait. |
| 0.88.0 | iPhone 17, iOS 27.0, SceneDelegate | Passed. Both landscape directions displayed. Final lock false. |
| 0.88.0 | Pixel 10 Pro, API 37 | Passed. Portrait → left → right → unlocked portrait. |

### Sensor regression on RN 0.81.4

The Pixel 10 Pro ran package B in a fresh consumer using the [#20](https://github.com/whitestranger7/react-native-orientation-turbo/issues/20) listener pattern, including resubscription on each state change. T15 and T19c gave these readings.

| Input | Physical events | UI |
|---|---|---|
| 32 readings within 20° of landscape left | None | Landscape left |
| Brief reversals, gaps and flat readings | None | Landscape left |
| Slow landscape left to portrait | One portrait | Landscape left at callback, portrait when settled |
| Start turning, immediately background, return to landscape before foreground | None during the transition | Landscape left on return |
| Hold portrait after foreground | One portrait | Portrait when settled |

### Device observations

These are observations from source A. **Passed** applies to the inputs described in each row. When a procedure needs additional observations they appear under [outstanding cases](#outstanding-cases).

- D1 was an iPhone 17 on iOS 27.0. D2 included a 13-inch iPad Pro M4 on iPadOS 18.6 and 26.5 and a 13-inch iPad Pro M5 on 27.0. A separate resizable M5 fixture ran full screen.
- D4 was a Pixel 10 Pro and D5 a Pixel Tablet, both API 37. Rotation inputs were emulator acceleration changes. Dimensions below are rounded logical window units.

| Test | Target | Result and observation |
|---|---|---|
| T1 | D1, D2, D4, D5 | Passed startup. Native portrait lock was set before JS. D5 displayed landscape right with the request recorded. |
| T2 | D1, D2 | Passed unlock event and state. The iPhone could stay landscape after unlocking. |
| T2 | D4, D5 | Passed. With auto-rotate on, the unlocked UI followed sensor changes relative to each display's natural orientation. |
| T3 | D1, D2, D4 | Passed. Portrait requests returned the UI to portrait. D4 remained portrait during physical landscape events. |
| T4 | D1, D2, D4 | Passed both landscape locks, including with portrait-only plist defaults on D1. D4's unlocked sensor directions also matched. |
| T5 | D1 | Passed. The upside-down request after unlock left the lock false with no event. |
| T5 | D2, D4 | Passed. Both the event and UI read reported `PORTRAIT_UPSIDE_DOWN`. |
| T6 | D1, D2, D4 | Passed. A burst of portrait, inverted, left, right, unlock, portrait, left, right, unlock produced nine ordered events on D2 and D4 and eight on D1. All ended unlocked. |
| T7 | D4 | Passed. Zero physical events while stopped. Events resumed on start. |
| T8 | D1, D4, D5 | Passed. Auto-rotate returned null on D1 and tracked the setting on Android. Lock capability was true on D1 and D4 and false on D5. |
| T9 | D1, D2, D4 | Passed. All-orientations modals took supported locks on the first request. Default iOS modals stayed portrait while recording landscape locks. |
| T10 | D1, D2, D4 | Passed. Default iOS modals showed portrait and dismissal restored landscape with the lock set. All-orientations modals and both Android modals retained landscape. |
| T11 | D1, D2, D4 | Passed. One right lock after the one-second timer, then an unlocked state. |
| T12 | D1, D2 on 27.0 | Passed locked return. Background → active retained landscape left. |
| T12 | D4 | Passed. Background sensor changes produced no callbacks until foreground. The lock survived return and unlocked tracking resumed. |
| T13 | D5 | Passed. Requests changed lock state while the display continued to follow the sensor. |
| T14 | D1, D2 | Passed. A Swift call to `OrientationTurbo.shared.lockToLandscape("LEFT")` after JS attached produced exactly one matching event and changed the UI. |
| T15 | D4, D5 | Passed simulated tilts, brief reversals, gap and flat inputs, stop and slow rotation. No stale event from an abandoned zone. |
| T16 | D1, D2 | Passed settled UI reads after left, right and portrait requests with tracking stopped. |
| T17 | D4, D5 | Passed. Before attachment, the last unlock overrode a portrait manifest default and the last landscape request set the lock. Recreation did not replay lock events. On D4 another native landscape override survived backgrounding. D5 ignored geometry requests. |
| T18 | Resizable iPadOS 27.0 fixture | Passed the [mask sequence](#two-scene-mask-sequence) with one foreground and one background scene. |
| T19a | D4, D5 | Passed. On D4 a landscape event arrived while the UI stayed portrait. D5 followed the sensor despite the lock. |
| T19b | D4, D5 | Passed. Auto-rotate off kept the UI at portrait on D4 and landscape right on D5 while physical events changed. |
| T19c | D4, D5 | Passed. Sustained rotation changed the physical reading. Settled UI matched the final orientation. |
| Split screen | D4, D5 | Passed. D4 reported portrait at 427 × 471 and 427 × 327. D5 reported landscape right at 635 × 800 and 1147 × 800. Both retained display direction across window shapes. |
| JS reload | D1, D4 | Passed. After reloading React Native under a left lock, both reconnected locked left. Right, portrait, left and unlock each emitted one event. |

### Two-scene mask sequence

The iPad fixture requested landscape left. Each pair shows the raw UIKit mask returned for the first and second windows. The requested lock remained set throughout.

| Step | First | Second |
|---|---|---|
| Initial lock | 16 | 16 |
| Portrait-only and landscape-compatible modals | 2 | 16 |
| Both portrait-only | 2 | 2 |
| Dismiss first | 16 | 2 |
| Dismiss second | 16 | 16 |
| Immediately replace first portrait modal | 2 | 16 |
| Dismiss replacement | 16 | 16 |

The legacy no-argument callback also returned 16 after dismissal.

### Outstanding cases

- **Blocked locally** on D1 and D2. Simulator rotation input was unavailable. Complete the physical parts of T1–T4, T7, T11, T12, T16, T19a and T19c. Repeat the landscape-to-portrait unlock on a real iPhone. Check first reads after an independent rotation and backgrounding, including iOS 15 when available.
- **Unverified** on D3. The resizable full-screen fixture reported lock capability false and stayed portrait during landscape requests. Run T3, T4, T13, T18, T19a and T19c in an actual resized window. Repeat T18 with two simultaneously foreground scenes. The simulator backgrounded one scene during the recorded test.
- **Blocked locally** for RN 0.80 AppDelegate-only runtime with SDK <27. Only SDK 27.3 was installed. An older compiler build alone does not cover this.
- **Unverified** for real-device shake and the D5 background transition during the short T15 stability interval. Repeat with physical hardware for [#20](https://github.com/whitestranger7/react-native-orientation-turbo/issues/20). Physical callbacks do not guarantee that the UI transition has completed.

## Results log

Release candidate must have green CI and Compatibility runs; link them here. Build/unit-test results do not complete manual or consumer interaction checks.

Add one row per test ID or automated check and configuration. Record the exact commit/artifact, device and OS, RN version and SDK/toolchain, observed result, and a durable evidence link. Use **Passed**, **Failed**, **Blocked** (with reason), or **Unverified**. Keep earlier results tied to their source; rerun affected checks after relevant changes.

| Date (UTC) | Commit / package version + hash | Device / OS / presentation | RN / SDK / toolchain | Test ID / scope | Result / observation | Evidence |
|---|---|---|---|---|---|---|
