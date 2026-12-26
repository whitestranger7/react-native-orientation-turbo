# Migration Guide

- [3.x → 4.0 beta](#migrating-from-3x-to-40)
- [2.x → 3.0](https://github.com/whitestranger7/react-native-orientation-turbo/blob/3.0.0/docs/MIGRATION.md#migrating-from-2x-to-30)
- [2.1.x → 2.2.0](https://github.com/whitestranger7/react-native-orientation-turbo/blob/3.0.0/docs/MIGRATION.md#migrating-from-21x-to-220)

## Migrating from 3.x to 4.0

**Both v3 and v4 beta are actively maintained and supported.** Migration is optional. On React Native 0.89, keep [v3 with CocoaPods](https://github.com/whitestranger7/react-native-orientation-turbo/blob/v3/README.md#installation) or opt into v4 beta with SwiftPM. The v4 beta does not support CocoaPods. The stable v3 line uses the default npm channel and the v4 beta uses `@beta`. On React Native 0.80–0.88 use v3 with CocoaPods, even where an experimental SwiftPM preview exists. See the [version and peer requirements](../README.md#compatibility).

For v4 beta, use React Native 0.89.0 or newer on both platforms. Android still uses Gradle. For an Android-only app, complete the first two steps and rebuild with Gradle.

1. Upgrade the host to React Native 0.89 or newer, use its required React version and install its matching `@react-native/community-cli-plugin`. Check that every iOS native dependency supports SwiftPM. Keep your app changes under version control before converting the project.
2. [Install v4 beta](../README.md#v4-beta-with-swiftpm) and run `npx react-native-orientation-turbo setup`. Keep the existing AppDelegate callback and early locks. For a custom React Native config, merge the [iOS dependency entry](../README.md#swift-package-manager) manually.
3. For an existing CocoaPods app, follow [React Native's migration instructions](https://reactnative.dev/blog/2026/12/09/react-native-0.89) and run `npx react-native spm add --deintegrate` once. For an app already using SwiftPM, run `npx react-native spm update`. The CLI generates the app-local React Native packages, codegen headers and autolinking graph.
4. Open your `.xcodeproj`, clean the build folder and rebuild. Verify startup, both landscape locks, unlock and events on a simulator or device. If TypeScript follows generated symlinks into other dependencies, add `ios/build` to the app's existing `tsconfig.json` exclusions.

The Swift import remains `OrientationTurbo`. No changes are required to orientation names, calls or subscriptions.
