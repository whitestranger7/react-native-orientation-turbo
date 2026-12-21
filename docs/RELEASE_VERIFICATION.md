# v4 beta release verification

This record covers the SwiftPM-only v4 beta. Both [v3 and v4 beta](../README.md#compatibility) are supported. Track v3 CocoaPods checks separately.

Use [Manual Testing](TESTING.md) for procedures and required configurations. Results apply only to the recorded commit and installed artifact. **Unverified** means no matching candidate result has been recorded.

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
| RN 0.89.0 | iOS SwiftPM, SceneDelegate, launch and T1–T4 | Unverified |
| RN 0.89.0 | Android phone, launch and T1–T4 | Unverified |
| RN 0.89.1 | iOS SwiftPM, SceneDelegate, launch and T1–T4 | Unverified |
| RN 0.89.1 | Android phone, launch and T1–T4 | Unverified |

### Earlier development builds on 2026-12-21

These local archives used the development version `4.0.0` before the switch to `4.0.0-beta.0`. The results apply only to those archives based on `59eff82`. They do not complete the manual T1–T4 device rotation checks above. Each row used a fresh Community CLI 21.1.2 host with React 19.3.0 and the matching React Native CLI plugin. The two archives and the final documentation build (`bef53c27746ef40f7c1b8d0a375013ccd3e61454ef27881461c7c149c228a4a3`) differed only in README content.

| React Native | Development archive SHA-256 | iPhone 17 simulator, iOS 27.0, Xcode 27.3 | Android phone emulator, API 37, JDK 17 |
|---|---|---|---|
| 0.89.0 | `f8eb04419a5cb0cb6b770b1eb6e3f94448a61a73e7561eb153b02264142d1e39` | Passed SwiftPM build, launch and interaction checks | Passed build, launch and interaction checks |
| 0.89.1 | `34ab21d734753a354def4362426bd78a323efce3b7bf4a78c8f3827cde873ee4` | Passed SwiftPM build, launch and interaction checks. Also built and launched with `RN_STRICT_API=1`. | Passed AGP 9 build with built-in Kotlin, launch and interaction checks |

Both iOS apps resolved the installed library's `ios/Package.swift` and generated `OrientationTurboSpec`. The Release screen showed the unlock event without Metro. Instrumented hosts on both platforms verified the initial native portrait lock, both landscape directions, unlock, ordered lock events, modal dismissal, a delayed lock and listener removal. The iPhone ignored unsupported upside-down requests and restored landscape after the portrait-only modal. The Android emulator accepted upside-down locks and followed simulated rotations after unlock.

## Results log

Release candidate must have green CI and Compatibility runs; link them here. Build/unit-test results do not complete manual or consumer interaction checks.

Add one row per test ID or automated check and configuration. Record the exact commit/artifact, device and OS, RN version and SDK/toolchain, observed result, and a durable evidence link. Use **Passed**, **Failed**, **Blocked** (with reason), or **Unverified**. Keep earlier results tied to their source; rerun affected checks after relevant changes.

| Date (UTC) | Commit / package version + hash | Device / OS / presentation | RN / SDK / toolchain | Test ID / scope | Result / observation | Evidence |
|---|---|---|---|---|---|---|
