# Migrating an older React Native app to scenes

Scene adoption is independent of the [library version](../README.md#compatibility). Both v3 (CocoaPods only) and v4 beta (SwiftPM only) support scene-based hosts.

Apps built with the **iOS 27 SDK or newer need the UIScene lifecycle to launch on iOS 27 or newer**. This is a UIKit requirement, independent of Orientation Turbo. Apps built with an older SDK can continue using their legacy lifecycle after an OS update. See [Apple TN3187](https://developer.apple.com/documentation/technotes/tn3187-migrating-to-the-uikit-scene-based-life-cycle).

The React Native 0.89 template uses scenes. For v4 beta, use the [SwiftPM example](../example/ios/OrientationTurboExample) as the reference for AppDelegate and SceneDelegate. The orientation setup command configures callbacks and early locks. It cannot convert the app lifecycle.

### Older host templates

The following single-window example uses the React Native 0.80 factory API for v3 apps. Apps moving to v4 beta must also upgrade to React Native 0.89 or newer. Scene adoption does not require enabling multiple windows.

## Move window and React Native startup into SceneDelegate

Keep process-wide initialization in `AppDelegate.application(_:didFinishLaunchingWithOptions:)`, including any SDK initialization that must happen before scene connection. Remove its window creation and `startReactNative` call. Keep your existing `ReactNativeDelegate` class, including its `sourceURL`, `bundleURL`, and other custom overrides. It can remain in `AppDelegate.swift`; retain its existing React imports too.

Keep the library's required orientation callback in `AppDelegate`:

```swift
import UIKit
import OrientationTurbo

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
  // Older RN modules still read UIApplication.shared.delegate.window.
  var window: UIWindow?

  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    // Keep your process-wide initialization here.
    return true
  }

  func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
    return OrientationTurbo.shared.getSupportedInterfaceOrientations(for: window)
  }
}
```

Create `SceneDelegate.swift`, add it to your app target's **Compile Sources**, and replace `YourApp` below with the module name registered in `app.json`:

```swift
import UIKit
import React
import React_RCTAppDelegate
import ReactAppDependencyProvider
import OrientationTurbo

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?
  var reactNativeDelegate: ReactNativeDelegate?
  var reactNativeFactory: RCTReactNativeFactory?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }
    let delegate = ReactNativeDelegate()
    delegate.dependencyProvider = RCTAppDependencyProvider()
    let factory = RCTReactNativeFactory(delegate: delegate)
    reactNativeDelegate = delegate
    reactNativeFactory = factory
    window = UIWindow(windowScene: windowScene)
    (UIApplication.shared.delegate as? AppDelegate)?.window = window

    // Optional: move your existing early lock here, before React Native starts.
    OrientationTurbo.shared.lockToPortrait()
    factory.startReactNative(withModuleName: "YourApp", in: window, launchOptions: nil)
  }
}
```

Keep the `AppDelegate.window` property and assign the scene window to it: older RN modules, including 0.80's `RCTDeviceInfo`, still query it during orientation changes. Removing that property can cause an `unrecognized selector` crash even after scene adoption.

This example has no deep-link or notification integration, so it passes `nil` for launch options. In a customized app, move scene-specific work to scene callbacks. Handle cold-start URLs and activities from `connectionOptions`, subsequent URLs in `scene(_:openURLContexts:)`, and activities in `scene(_:continue:)`. Preserve your existing notification and SDK startup behavior. Follow the APIs supported by your React Native version: the 0.88 template's `connectionOptions:` factory overload and scene linking helpers are not available in 0.80. Do not simply copy that newer template into an older app.

## Register the scene

Add this to the app's `Info.plist`, merging with any existing configuration:

```xml
<key>UIApplicationSceneManifest</key>
<dict>
  <key>UIApplicationSupportsMultipleScenes</key>
  <false/>
  <key>UISceneConfigurations</key>
  <dict>
    <key>UIWindowSceneSessionRoleApplication</key>
    <array>
      <dict>
        <key>UISceneConfigurationName</key>
        <string>Default Configuration</string>
        <key>UISceneDelegateClassName</key>
        <string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
      </dict>
    </array>
  </dict>
</dict>
```

Use the actual Swift module and class name if your delegate differs. A `SceneDelegate.swift` file alone does not register a scene. If you already return a scene configuration from `application(_:configurationForConnecting:options:)`, reconcile that configuration with the manifest. Keep your launch screen configuration and orientation entries; scene migration does not replace them.

## Verify launch and orientation

Rebuild, install, and launch on an iOS 27 simulator or device with the iOS 27 SDK. A successful compile does not verify lifecycle integration. Check that the React Native screen appears, the early lock applies, and runtime locks and unlocking still work. Also test background/foreground transitions and any deep links or notification entry points your app supports. Test the oldest OS and Xcode versions your app supports before shipping.

Test the current scene-based template with the packed SwiftPM library.

```sh
scripts/compat-test.sh 0.89.1 --skip-android --ios-smoke
```

This check builds a Release app with bundled JavaScript and launches it without Metro on a matching iPhone simulator. It fails if the process exits during the first 15 seconds. Review `logs/ios-launch.png` to confirm rendering and use the [manual tests](TESTING.md) to check interactions.
