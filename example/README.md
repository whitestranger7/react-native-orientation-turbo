# Orientation Turbo example

This app exercises the local v4 library with React Native 0.89.1. On iOS it uses Swift Package Manager exclusively. For CocoaPods use the [supported v3 example](https://github.com/whitestranger7/react-native-orientation-turbo/tree/v3/example). See [compatibility](../README.md#compatibility) for the version requirements.

## Run from the repository root

Follow the [development prerequisites](../CONTRIBUTING.md#prerequisites), then install dependencies and start Metro.

```sh
yarn install --immutable
yarn example start
```

In a second terminal, run the commands for your platform.

### iOS

```sh
yarn example spm
yarn example ios
```

Repeat `yarn example spm` after changing native dependencies. For manual builds open `example/ios/OrientationTurboExample.xcodeproj`. React Native generates its binaries and codegen packages under `example/ios/build`. The app's [React Native config](react-native.config.js) points to the local workspace. For a published package, follow the [consumer setup](../README.md#swift-package-manager).

The orientation callback stays in `AppDelegate`. Set the early lock before React Native starts in `SceneDelegate`. See [scene migration](../docs/IOS_SCENES.md) for older templates.

### Android

```sh
yarn example android
```

## Verify the app

Run the [orientation scenarios](../docs/TESTING.md) on the relevant devices. To test a fresh SwiftPM consumer with the packaged library, run `scripts/compat-test.sh 0.89.1 --skip-android --ios-smoke` on macOS.
