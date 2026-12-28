# react-native-orientation-turbo 🚀

Control orientation in React Native apps, lock the screen before startup and subscribe to orientation changes on iOS and Android.

## Which version should I use?

**Both v3 stable and v4 beta are supported.** Choose the version that matches your app’s iOS build system. If you already use v3, you can keep receiving fixes without migrating.

| Version | iOS | React Native | npm install | Code and fixes |
| --- | --- | --- | --- | --- |
| [v3 stable](#v3-stable-with-cocoapods) | CocoaPods only | 0.80–0.89 | `react-native-orientation-turbo@3` | [`v3`](https://github.com/whitestranger7/react-native-orientation-turbo/tree/v3) |
| [v4 beta](#v4-beta-with-swiftpm) | Swift Package Manager (SwiftPM) only | 0.89.0+ | `react-native-orientation-turbo@beta` | [`main`](https://github.com/whitestranger7/react-native-orientation-turbo/tree/main) |

**A plain npm install selects v3** through the `latest` tag. The default GitHub branch (`main`) tracks v4 beta. Merging code into `main` does not publish an npm version or move `latest`.

On React Native 0.89, either version works. Keep v3 for an existing CocoaPods app. Choose v4 beta if your app and its native dependencies use SwiftPM. Android uses Gradle in both versions, with the same JavaScript API. For Android-only apps, use v3 for stability or opt into v4 beta on React Native 0.89+.

[Install v3](#v3-stable-with-cocoapods) · [Install v4 beta](#v4-beta-with-swiftpm) · [Switch from v3](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/MIGRATION.md#migrating-from-3x-to-40)

## Features

- **Modern Architecture**: Built with React Native Turbo Modules
- **Cross Platform**: Support for both iOS and Android
- **Orientation Locking**: Lock to portrait or landscape orientations
- **Early Orientation Locking**: Lock orientation before React Native loads (before bootsplash)
- **AndroidManifest.xml Sync**: Automatic synchronization with Android manifest orientation settings
- **State Synchronization**: Seamless state sync between Native and JavaScript contexts
- **Event Subscriptions**: Subscribe to orientation changes with live updates
- **TypeScript**: Full TypeScript support with type definitions
- **Performance**: Native performance with Turbo Module architecture

## Requirements

Both lines require the React Native New Architecture, iOS 15.1+ or Android API 24+, and the build tools for your React Native version.

### Compatibility

React Native [0.87 and 0.88 offered experimental SwiftPM support](https://reactnative.dev/blog/2026/10/19/react-native-0.88). Use v3 with CocoaPods on these versions. The v4 beta requires [React Native 0.89.0](https://reactnative.dev/blog/2026/12/09/react-native-0.89) or newer on both platforms. We tested 0.89.0 and 0.89.1. Use the React version required by your React Native release (`^19.3.0` for those two versions).

On React Native 0.80 and 0.81, keep the New Architecture enabled for v3. Upgrading React Native alone does not switch your app from CocoaPods to SwiftPM.

Known limitations:

- **iPad**: locks only apply when the app sets `UIRequiresFullScreen` ([iPad](#ipad)).
- **Android 16+ large screens** (600dp and wider): the system ignores locks for apps targeting API 36+ ([details](#android-16-large-screens)).
- **Upside-down**: iPhones without a Home button never rotate upside-down; some Android phones don't either.
- **`<Modal>` on iOS**: a lock is suspended while a portrait-only modal is shown ([details](#using-modal-with-a-lock-ios)).

Use `canLockOrientation()` to check at runtime whether locks are applied.

Want to contribute? The development toolchain is described in the [contributing guide](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/CONTRIBUTING.md#prerequisites).

## Installation

### v3 stable with CocoaPods

Install the supported 3.x line with npm or Yarn. Specifying `@3` keeps your dependency on that major version even if the default changes later.

```sh
npm install react-native-orientation-turbo@3
# or
yarn add react-native-orientation-turbo@3
```

Continue with the **[v3 setup instructions](https://github.com/whitestranger7/react-native-orientation-turbo/blob/v3/README.md#automatic-setup)**, including the CocoaPods step on iOS. The [v3 example](https://github.com/whitestranger7/react-native-orientation-turbo/tree/v3/example) shows the integration. The setup sections below cover v4 beta.

### v4 beta with SwiftPM

Check the [npm tags](https://www.npmjs.com/package/react-native-orientation-turbo?activeTab=versions). When `beta` is listed, opt in explicitly with npm or Yarn.

```sh
npm install react-native-orientation-turbo@beta
# or
yarn add react-native-orientation-turbo@beta
```

To pin the first beta after publication, use `npm install --save-exact react-native-orientation-turbo@4.0.0-beta.0`.

To try a local build, run `yarn install --immutable && yarn prepare && npm pack --ignore-scripts` from the v4 source and install the resulting `.tgz` in your app.

For an existing CocoaPods project, follow the [migration guide](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/MIGRATION.md#migrating-from-3x-to-40) before configuring SwiftPM.

React Native resolves the JavaScript spec and local Swift packages together from the installed npm package. The host app supplies the React Native binaries and generated code. Adding the repository URL directly in Xcode is unsupported.

### Automatic setup

For v4 beta, run the following command from your app’s root directory. For v3, use the [CocoaPods guide](https://github.com/whitestranger7/react-native-orientation-turbo/blob/v3/README.md#automatic-setup).

```sh
npx react-native-orientation-turbo setup
```

It applies the native setup described below:

- **iOS:** adds `import OrientationTurbo` and the required `application(_:supportedInterfaceOrientationsFor:)` method to `AppDelegate.swift`, in both legacy and scene-based apps. When building with the **iOS 27 SDK or newer**, legacy apps also need the separate [scene lifecycle migration](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/IOS_SCENES.md).
- **Android:** nothing is required.

Options:

- `--lock <orientation>`: also lock orientation before React Native starts (see [Early Orientation Locking](#early-orientation-locking)), in `SceneDelegate.swift` or `AppDelegate.swift` and in `MainActivity.kt`. One of `portrait`, `portrait-upside-down`, `landscape-left`, `landscape-right`.
- `--dry-run`: show what would change without writing anything.

Running it again is safe: steps that are already set up are skipped. If a file doesn't look like the React Native template (for example an Objective-C `AppDelegate.mm`, a Java `MainActivity`, or an existing custom `supportedInterfaceOrientationsFor`), that step isn't changed: the command reports that the setup was not successful, prints the manual steps, and exits with a non-zero code. Follow the manual setup below in that case.

If your AppDelegate already returns `OrientationTurbo.shared.getSupportedInterfaceOrientations()` (the 2.x setup), the command updates it to pass `window`. This keeps modal lock suspension and restoration local to the queried window's scene. Existing no-argument calls still work, but multi-window apps should forward `window` as shown below.

Setup also checks Swift files in the AppDelegate folder and its subfolders, excluding dependency and build directories. A forwarding callback in a separate extension is recognized, and a legacy no-argument callback is upgraded in that file. Custom or unsupported callbacks require a manual update in the reported file.

Comments and quoted examples do not count as setup. An existing early lock must match `--lock` and run before React Native startup (before `super.onCreate` on Android); otherwise the command reports the existing choice or unsupported placement and asks you to update it manually. If both AppDelegate and SceneDelegate contain startup code, setup reports the ambiguity.

On iOS, setup also creates `react-native.config.cjs` if the app has no React Native configuration. If you already have one, verify the [SwiftPM entry](#swift-package-manager) in that file. Run `npx react-native spm update` from the app root and rebuild the app.

The command configures orientation support; it does not migrate your app's lifecycle. It warns when React Native starts in `AppDelegate`. A successful setup does not verify that the app can launch with your chosen SDK.

### iOS Setup

These manual steps cover v4 beta with SwiftPM. For CocoaPods, use the [v3 iOS setup](https://github.com/whitestranger7/react-native-orientation-turbo/blob/v3/README.md#ios-setup). The SDK requirement below applies to both versions.

#### iOS 27 SDK: scene lifecycle required

Apps built with the **iOS 27 SDK or newer must use the UIScene lifecycle to launch on iOS 27 or newer**. Updating the device OS alone does not impose this requirement on apps built with an older SDK. React Native templates before 0.88 use the legacy lifecycle: [migrate those apps to scenes](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/IOS_SCENES.md), or upgrade to a scene-based template. Adding the orientation callback alone does not perform this migration. Multiple windows are not required. See [Apple TN3187](https://developer.apple.com/documentation/technotes/tn3187-migrating-to-the-uikit-scene-based-life-cycle).

#### Swift Package Manager

Use a SwiftPM app with `@react-native/community-cli-plugin` at the same version as `react-native`. Follow the [migration guide](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/MIGRATION.md#migrating-from-3x-to-40) first if the app still uses CocoaPods.

1. Enable iOS discovery in the app's React Native config. Community CLI 21.1.2 needs an explicit entry for a library without a podspec. Merge the dependency into your existing config or use this as `react-native.config.cjs` in the app root.

```js
module.exports = {
  dependencies: {
    'react-native-orientation-turbo': { platforms: { ios: {} } },
  },
};
```

Run `npx react-native spm update`. The output should identify `OrientationTurbo` as a self-managed Swift package and generate `OrientationTurboSpec`. Open the app's `.xcodeproj` to build in Xcode.

2. Add the orientation support method to your `AppDelegate.swift`. This is required in **every** app, whether or not it uses a `SceneDelegate`:

```swift
import OrientationTurbo  // Add this import

// Inside your AppDelegate class:
func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
  return OrientationTurbo.shared.getSupportedInterfaceOrientations(for: window)
}
```

Where React Native starts depends on your app's lifecycle:

**AppDelegate-only apps** (the React Native template up to 0.87, built with an SDK older than 27). React Native starts in `AppDelegate.swift`:

```swift
import UIKit
import React
import React_RCTAppDelegate
import ReactAppDependencyProvider
import OrientationTurbo  // Add this import

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
  var window: UIWindow?

  var reactNativeDelegate: ReactNativeDelegate?
  var reactNativeFactory: RCTReactNativeFactory?

  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    // ... your existing React Native setup ...
    return true
  }

  // Add this method
  func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
    return OrientationTurbo.shared.getSupportedInterfaceOrientations(for: window)
  }
}
```

**SceneDelegate apps** (the React Native template from 0.88). React Native starts in `SceneDelegate.swift`, but the orientation method still goes in `AppDelegate.swift`:

```swift
import UIKit
import OrientationTurbo  // Add this import

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    true
  }

  // Add this method
  func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
    return OrientationTurbo.shared.getSupportedInterfaceOrientations(for: window)
  }
}
```

The [example app](https://github.com/whitestranger7/react-native-orientation-turbo/tree/main/example/ios/OrientationTurboExample) uses the SceneDelegate setup.

3. Configure sensible orientation defaults in `Info.plist` (`UISupportedInterfaceOrientations`, and `UISupportedInterfaceOrientations~ipad` for iPad). UIKit uses these defaults when the app delegate does not supply an orientation mask. With the callback above, the library supplies the runtime app mask: a portrait-only plist does **not** prevent a landscape lock. UIKit also checks the visible controller's supported orientations and device/system restrictions. See [Apple's orientation callback documentation](https://developer.apple.com/documentation/uikit/uiapplicationdelegate/application%28_%3Asupportedinterfaceorientationsfor%3A%29).

On iPhones without a Home button, portrait upside-down locks are ignored without changing state or emitting a lock event. Other accepted locks record the requested state immediately; UIKit applies rotation asynchronously. A custom controller or system policy can prevent rotation, so `isLocked()` describes the request, not proof that the UI rotated. Use `getCurrentOrientation()` to read the UI orientation. Keep any app-specific orientation policy in your app and avoid requesting locks it disallows. Unlocking restores the library's `.all` mask; it does not restore the plist defaults.

#### iPad

iPadOS **ignores orientation locks for apps that support resizing**, which is the default. To lock orientation on iPad, the app has to opt out of resizing with `UIRequiresFullScreen`:

```xml
<key>UIRequiresFullScreen</key>
<true/>
```

Apple has deprecated this key and recommends supporting all orientations instead ([TN3192](https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key)). What we measured with a lock applied at launch:

| iPadOS | Without `UIRequiresFullScreen` | With `UIRequiresFullScreen`                                            |
| ------ | ------------------------------ | ---------------------------------------------------------------------- |
| 18     | lock ignored                   | lock applied                                                           |
| 26     | lock ignored                   | app opens in a window with the locked shape; the screen doesn't rotate |
| 27     | lock ignored                   | lock applied                                                           |

Use [`canLockOrientation()`](#canlockorientation-boolean) to find out at runtime whether locks will apply. Also note that iPhones without a Home button never support portrait upside-down.

### Android Setup

No additional setup required for Android.

> **Note**: The library automatically syncs with your `AndroidManifest.xml` orientation settings. If you have `android:screenOrientation` set in your manifest, the library will respect and sync with those settings into state on initialization.

#### Using `<Modal>` with a lock (iOS)

React Native's `<Modal>` only supports portrait on iOS unless you set `supportedOrientations`. If the app is locked to landscape and you show a portrait-only Modal, UIKit would throw `UIApplicationInvalidInterfaceOrientation`. The library prevents the crash: while such a Modal is shown, the lock is suspended (the Modal appears in portrait and a warning is logged), and it's re-applied when the Modal closes.

To keep the locked orientation while the Modal is open, list it in `supportedOrientations`:

```tsx
<Modal supportedOrientations={['landscape-left', 'landscape-right']}>
  {/* ... */}
</Modal>
```

#### Android 16+ large screens

For apps that **target Android 16 (API 36) or higher**, Android **ignores orientation locks on displays with a smallest width of 600dp or more** (tablets, unfolded foldables): `android:screenOrientation` and `setRequestedOrientation()` have no effect there. Phones and folded foldables are not affected. See [Android 16 behavior changes](https://developer.android.com/about/versions/16/behavior-changes-16).

Locks still apply on those screens when:

- the app is a game (`android:appCategory="game"` in the manifest), or
- the app opts out with the `PROPERTY_COMPAT_ALLOW_RESTRICTED_RESIZABILITY` property. This opt-out is **temporary**: it stops working once the app targets API 37.

```xml
<application ...>
  <property android:name="android.window.PROPERTY_COMPAT_ALLOW_RESTRICTED_RESIZABILITY"
            android:value="true" />
</application>
```

`canLockOrientation()` returns `false` when locks won't apply. It can't detect users who switched the app back to its default behaviour in the device's aspect-ratio settings; for them, locks apply even though it returns `false`.

## Migration Guide

Moving to [v4 beta](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/MIGRATION.md#migrating-from-3x-to-40) is optional. The JavaScript API and native orientation callbacks are unchanged from v3. Apps coming from 2.x should first review the [v3 changes to landscape events and displayed orientation](https://github.com/whitestranger7/react-native-orientation-turbo/blob/v3/docs/MIGRATION.md#migrating-from-2x-to-30).

## Usage

```typescript
import {
  lockToPortrait,
  lockToLandscape,
  unlockAllOrientations,
  getCurrentOrientation,
  isLocked,
  getDeviceAutoRotateStatus,
  onOrientationChange,
  onLockOrientationChange,
  startOrientationTracking,
  stopOrientationTracking,
  PortraitDirection,
  Orientation,
  LandscapeDirection,
  type OrientationSubscription,
  type LockOrientationSubscription,
  type DeviceAutoRotateStatus,
} from 'react-native-orientation-turbo';
```

### Basic Examples

```typescript
// Starts tracking native sensors for onOrientationChange.
startOrientationTracking();

// Stops tracking native sensors.
stopOrientationTracking();

// Lock to portrait orientation
lockToPortrait();

// Lock to portrait UPSIDE_DOWN orientation
lockToPortrait(PortraitDirection.UPSIDE_DOWN);

// Lock to landscape left
lockToLandscape(LandscapeDirection.LEFT);

// Lock to landscape right
lockToLandscape(LandscapeDirection.RIGHT);

// Unlock all orientations (allow rotation)
unlockAllOrientations();

// Get the orientation currently displayed by the interface
const currentOrientation = getCurrentOrientation();
console.log(currentOrientation); // 'PORTRAIT' | 'PORTRAIT_UPSIDE_DOWN' | 'LANDSCAPE_LEFT' | 'LANDSCAPE_RIGHT'

// Check if orientation is currently locked
const locked = isLocked();
console.log(locked); // true | false

// Get device auto-rotate status (Android only). iOS will return null
const autoRotateStatus = getDeviceAutoRotateStatus();
console.log(autoRotateStatus); // { isAutoRotateEnabled: boolean, canDetectOrientation: boolean } | null

// Subscribe to lock orientation changes
onLockOrientationChange(({ orientation, isLocked }) => {
  // Your code there
});

// Subscribe to device orientation changes
onOrientationChange(({ orientation }) => {
  // Your code there
});
```

## API Reference

### Methods

#### `startOrientationTracking(): void`

Starts using native sensors to track device orientation changes.
When device is physically rotates - sensors are detecting changes and expose it via `onOrientationChange` subscription.
Drains battery faster and uses device power resources.
Recommended to use only when sensors are needed and remove when not needed remove sensors tracking by using `stopOrientationTracking`.

```typescript
startOrientationTracking();
```

#### `stopOrientationTracking(): void`

Stops using native sensors if it's used. Physical devices rotation would no longer be tracked.

```typescript
stopOrientationTracking();
```

#### `lockToPortrait(direction?: PortraitDirection): void`

Locks the device orientation to portrait mode.

**Parameters:**

- `direction?`: `PortraitDirection.UP` or `PortraitDirection.UPSIDE_DOWN` or `undefined`

```typescript
import { PortraitDirection } from 'react-native-orientation-turbo';

lockToPortrait(); // same as lockToPortrait(PortraitDirection.UP)
lockToPortrait(PortraitDirection.UP);
lockToPortrait(PortraitDirection.UPSIDE_DOWN);
```

> **Note:** iPhones without a Home button don't support portrait upside-down. On those devices `lockToPortrait(PortraitDirection.UPSIDE_DOWN)` is ignored: `isLocked()` and the current lock stay as they were, and no lock event is sent.

#### `lockToLandscape(direction: LandscapeDirection): void`

Locks the device orientation to landscape mode in the specified direction.

**Parameters:**

- `direction`: `LandscapeDirection.LEFT` (bottom edge of the device on the left) or `LandscapeDirection.RIGHT` (bottom edge on the right)

Any other value is ignored: the lock doesn't change, no event is sent, and a warning is logged. The same applies to `lockToPortrait` with a direction other than `UP` / `UPSIDE_DOWN`.

```typescript
import { LandscapeDirection } from 'react-native-orientation-turbo';

lockToLandscape(LandscapeDirection.LEFT);
lockToLandscape(LandscapeDirection.RIGHT);
```

#### `unlockAllOrientations(): void`

Unlocks the orientation, allowing the device to rotate freely based on device rotation.

```typescript
unlockAllOrientations();
```

#### `getCurrentOrientation(): string`

Returns the orientation the **screen currently shows** (the UI orientation), on both platforms. This is not necessarily the locked orientation: for example, on Android 16+ large screens the system ignores locks, and this returns what is actually on screen. Use `isLocked()` to find out whether a lock was requested.

On iOS the value updates once the interface finishes rotating, even when tracking is stopped. A read right after a lock call can still return the previous orientation.

**Returns:** `'PORTRAIT'` | `'PORTRAIT_UPSIDE_DOWN'` | `'LANDSCAPE_LEFT'` | `'LANDSCAPE_RIGHT'` (see [Orientation](#orientation) for what left and right mean)

```typescript
const orientation = getCurrentOrientation();
```

#### `isLocked(): boolean`

Returns whether the orientation is currently locked.

**Returns:** `true` if orientation is locked, `false` if unlocked

```typescript
const locked = isLocked();
```

#### `canLockOrientation(): boolean`

Returns whether the OS will apply orientation locks for this app.

**Returns:** `false` where the system ignores locks: on iPad when the app supports resizing (no `UIRequiresFullScreen`, see [iPad](#ipad)), and on Android 16+ large screens for apps targeting API 36+ (see [Android 16+ large screens](#android-16-large-screens)). `true` otherwise.

```typescript
if (!canLockOrientation()) {
  // Lay the UI out for any orientation instead of relying on a lock
}
```

#### `getDeviceAutoRotateStatus(): DeviceAutoRotateStatus | null`

**Android only.** Returns information about the device's auto-rotate settings and orientation detection capabilities.

**Returns:**

- `DeviceAutoRotateStatus` object on Android
- `null` on iOS (not supported)

> **iOS Limitation:** This method is not available on iOS due to platform restrictions. See [iOS Auto-Rotate Detection Limitations](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/IOS_AUTO_ROTATE_LIMITATIONS.md) for detailed explanation and alternative approaches.

**DeviceAutoRotateStatus Properties:**

- `isAutoRotateEnabled`: `boolean` - Whether auto-rotate is enabled in device settings
- `canDetectOrientation`: `boolean` - Whether the device can detect orientation changes

```typescript
import { getDeviceAutoRotateStatus } from 'react-native-orientation-turbo';

const status = getDeviceAutoRotateStatus();
if (status) {
  console.log('Auto-rotate enabled:', status.isAutoRotateEnabled);
  console.log('Can detect orientation:', status.canDetectOrientation);
} else {
  console.log('Auto-rotate status not supported on this platform');
}
```

### Subscriptions

#### `onLockOrientationChange(callback: (subscription: LockOrientationSubscription) => void)`

Reports lock and unlock requests.

On Android, lock events follow request order and describe each request, even if a newer request has already updated `isLocked()`. The event describes the requested lock, rather than confirming that the screen has finished rotating.

If no Activity is available, Android retains the latest lock or unlock and applies it when the React Native host resumes. Activity recreation also reapplies that request, without emitting another lock event. A resume doesn't override orientation changes made by other code on the same Activity (for example, a video player going fullscreen). Explicit requests take precedence over manifest defaults.

**Parameters:**

- `callback`: Function called when lock state orientation changes, receives `LockOrientationSubscription` object

**Returns:** Subscription object with `remove()` method to unsubscribe

```typescript
import { onLockOrientationChange } from 'react-native-orientation-turbo';

const subscription = onLockOrientationChange(({ orientation, isLocked }) => {
  console.log('Current orientation:', orientation);
  console.log('Is locked:', isLocked);
});

// Unsubscribe when no longer needed
subscription.remove();
```

**React Hook Example:**

```typescript
import { useEffect, useRef } from 'react';
import type { EventSubscription } from 'react-native';

import { onLockOrientationChange } from 'react-native-orientation-turbo';

const MyComponent = () => {
  const lockListenerSubscription = useRef<null | EventSubscription>(null);

  useEffect(() => {
    lockListenerSubscription.current = onLockOrientationChange(({ orientation, isLocked }) => {
      // Handle orientation change
      console.log('Orientation:', orientation, 'Locked:', isLocked);
    });

    return () => {
      lockListenerSubscription.current?.remove();
      lockListenerSubscription.current = null;
    }; // Clean up subscription
  }, []);

  return <View>{/* Your component */}</View>;
};
```

#### `onOrientationChange(callback: (subscription: OrientationSubscription) => void)`

Reports the physical device orientation while tracking is started. Events can arrive before or after the UI rotates, and can differ from the displayed orientation under a lock or when system auto-rotate is disabled. They do not signal completion of a UI transition.

Use `getCurrentOrientation()` for a synchronous UI orientation read. For responsive layout, use React Native's [useWindowDimensions](https://reactnative.dev/docs/usewindowdimensions) or a view's [onLayout](https://reactnative.dev/docs/view#onlayout) to respond to the available size; neither is a rotation-animation completion event. v3.0 has no interface-orientation subscription.

For notch and navigation-bar padding, use per-edge safe-area insets (for example [useSafeAreaInsets()](https://appandflow.github.io/react-native-safe-area-context/docs/api/use-safe-area-insets/) or `SafeAreaView` from `react-native-safe-area-context`); they follow the displayed UI on both platforms.

**Parameters:**

- `callback`: Function called when device physical orientation changes, receives `OrientationSubscription` object

On Android the orientation comes from the accelerometer. A change is reported after readings stay within 30° of a new orientation for about 200 ms. Brief excursions are filtered; motion that remains in another zone long enough can still produce an event. This delay does not wait for Android's screen rotation. On iOS events follow device-orientation notifications, without the Android settling delay.

On Android, leaving that zone or receiving an unknown reading cancels the pending event. Re-entering the zone requires a fresh 200 ms interval. Pausing or stopping tracking also cancels pending events.

**Returns:** Subscription object with `remove()` method to unsubscribe

```typescript
import { onOrientationChange } from 'react-native-orientation-turbo';

const subscription = onOrientationChange(({ orientation }) => {
  console.log('Current device orientation:', orientation);
});

// Unsubscribe when no longer needed
subscription.remove();
```

**React Hook Example:**

```typescript
import { useEffect, useRef } from 'react';
import type { EventSubscription } from 'react-native';

import { onOrientationChange } from 'react-native-orientation-turbo';

const MyComponent = () => {
  const listenerSubscription = useRef<null | EventSubscription>(null);

  useEffect(() => {
    listenerSubscription.current = onOrientationChange(({ orientation }) => {
      // Handle orientation change
      console.log('Orientation:', orientation);
    });

    return () => {
      listenerSubscription.current?.remove();
      listenerSubscription.current = null;
    }; // Clean up subscription
  }, []);

  return <View>{/* Your component */}</View>;
};
```

### Types

#### `LandscapeDirection`

```typescript
enum LandscapeDirection {
  LEFT = 'LEFT', // bottom edge (home indicator / navigation bar side) on the left: device turned 90° clockwise
  RIGHT = 'RIGHT', // bottom edge on the right: device turned 90° counter-clockwise
}
```

Left and right mean the same physical position on iOS and Android, for locks, `getCurrentOrientation()` and `onOrientationChange` alike.
On iOS this is `UIInterfaceOrientation.landscapeLeft` / `landscapeRight`; on Android `SCREEN_ORIENTATION_REVERSE_LANDSCAPE` / `SCREEN_ORIENTATION_LANDSCAPE`.

#### `PortraitDirection`

```typescript
enum PortraitDirection {
  UP = 'UP',
  UPSIDE_DOWN = 'UPSIDE_DOWN', // not supported on iPhones with Face ID
}
```

#### `Orientation`

```typescript
enum Orientation {
  PORTRAIT = 'PORTRAIT',
  PORTRAIT_UPSIDE_DOWN = 'PORTRAIT_UPSIDE_DOWN',
  LANDSCAPE_LEFT = 'LANDSCAPE_LEFT',
  LANDSCAPE_RIGHT = 'LANDSCAPE_RIGHT',
  FACE_UP = 'FACE_UP', // iOS only
  FACE_DOWN = 'FACE_DOWN', // iOS only
}
```

#### `LockOrientationSubscription`

```typescript
type LockOrientationSubscription = {
  orientation: Orientation | null;
  isLocked: boolean;
};
```

#### `OrientationSubscription`

```typescript
type OrientationSubscription = {
  orientation: Orientation;
};
```

#### `DeviceAutoRotateStatus`

```typescript
type DeviceAutoRotateStatus = {
  isAutoRotateEnabled: boolean;
  canDetectOrientation: boolean;
};
```

## Advanced Features

### Early Orientation Locking

Lock orientation before React Native loads (useful for preventing orientation changes during app initialization/bootsplash):

**iOS - AppDelegate-only apps (`AppDelegate.swift`):**

```swift
func application(
  _ application: UIApplication,
  didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
) -> Bool {
  // Lock orientation BEFORE React Native loads
  OrientationTurbo.shared.lockToPortrait()

  // ... your existing React Native setup (factory.startReactNative(...)) ...
  return true
}
```

**iOS - SceneDelegate apps (`SceneDelegate.swift`):**

```swift
func scene(
  _ scene: UIScene,
  willConnectTo session: UISceneSession,
  options connectionOptions: UIScene.ConnectionOptions
) {
  // ... create the window and the React Native factory ...

  // Lock orientation BEFORE React Native loads
  OrientationTurbo.shared.lockToPortrait()

  reactNativeFactory?.startReactNative(
    withModuleName: "YourAppName",
    in: window,
    connectionOptions: connectionOptions
  )
}
```

**Android - MainActivity.kt:**

```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
    // Lock orientation BEFORE React Native loads
    OrientationTurbo.lockToPortrait(this)

    super.onCreate(savedInstanceState)
}
```

### AndroidManifest.xml Synchronization

The library automatically syncs with your Android manifest orientation settings:

```xml
<activity android:screenOrientation="portrait">
  <!-- Library will automatically sync to portrait on initialization -->
</activity>
```

### State Synchronization

Early orientation locks are automatically synchronized with your JavaScript context when the library initializes, ensuring consistent state across native and JavaScript.

For comprehensive documentation on advanced features, early orientation locking, state synchronization, and integration patterns, see **[Advanced Usage Guide](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/ADVANCED_USAGE.md)**.

For detailed information on using the library natively in iOS and Android applications, including architecture, restrictions, and best practices, see **[Native Usage Guide](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/docs/NATIVE_USAGE.md)**.

## Testing with Jest

The library is a native module, so it can't run inside Jest. Use the bundled mock, which needs no extra Jest configuration (no `transformIgnorePatterns`):

```js
// jest.config.js
module.exports = {
  preset: '@react-native/jest-preset',
  setupFiles: ['react-native-orientation-turbo/jest/setup'],
};
```

Or mock it in a single test file:

```ts
jest.mock('react-native-orientation-turbo', () =>
  require('react-native-orientation-turbo/jest/mock')
);
```

Public API functions are `jest.fn()` mocks. The mock starts unlocked in portrait and keeps requested locks, physical orientation and displayed UI orientation separate. By default, supported locks and unlocked portrait/landscape rotations update the UI immediately. Lock events describe the request; orientation events describe the physical device. Callbacks run synchronously, without native rotation delays or Android's 200 ms settling interval.

The mock always accepts portrait upside-down; on iPhones without a Home button, the native library ignores that request without changing lock state or emitting a lock event.

Test helpers:

- `__setDeviceOrientation(value)`: changes physical orientation and notifies listeners while tracking is on. Portrait/landscape readings also update the UI when unlocked or locks are ignored; `FACE_UP`/`FACE_DOWN` leave the UI unchanged.
- `__setInterfaceOrientation(value)`: sets the displayed orientation without changing device orientation, requested locks or emitting events. Accepts only portrait/landscape values; invalid values throw `RangeError`. Later simulated locks/rotations can update the UI again.
- `__setCanLockOrientation(false)`: makes subsequent lock/unlock requests leave the UI unchanged while still recording requested state and emitting lock events. Changing capability alone does not rotate the UI.
- `__reset()`: resets all state, listeners and recorded API calls.

```ts
import {
  getCurrentOrientation,
  isLocked,
  lockToLandscape,
  LandscapeDirection,
  onOrientationChange,
  startOrientationTracking,
} from 'react-native-orientation-turbo';
import {
  __reset,
  __setDeviceOrientation,
  __setInterfaceOrientation,
  __setCanLockOrientation,
} from 'react-native-orientation-turbo/jest/mock';

beforeEach(() => __reset()); // state, listeners and recorded calls

test('locks to landscape', () => {
  lockToLandscape(LandscapeDirection.LEFT);
  expect(lockToLandscape).toHaveBeenCalledWith('LEFT');
});

test('reacts to rotation', () => {
  const listener = jest.fn();
  onOrientationChange(listener);
  startOrientationTracking();
  __setDeviceOrientation('LANDSCAPE_RIGHT'); // only reaches listeners while tracking is on
  expect(listener).toHaveBeenCalledWith({ orientation: 'LANDSCAPE_RIGHT' });
});

test('handles devices that ignore locks', () => {
  __setCanLockOrientation(false); // e.g. iPad or Android large screen
  lockToLandscape(LandscapeDirection.LEFT);
  expect(isLocked()).toBe(true);
  expect(getCurrentOrientation()).toBe('PORTRAIT');
});

test('reads the displayed orientation independently', () => {
  __setDeviceOrientation('FACE_UP');
  __setInterfaceOrientation('LANDSCAPE_RIGHT');
  expect(getCurrentOrientation()).toBe('LANDSCAPE_RIGHT');
});
```

## Complete Example

Please visit `example` folder on github page.

## Contributing

See the [contributing guide](https://github.com/whitestranger7/react-native-orientation-turbo/blob/main/CONTRIBUTING.md) to learn how to contribute to the repository and the development workflow.

## License

MIT

---

Made with [create-react-native-library](https://github.com/callstack/react-native-builder-bob)
