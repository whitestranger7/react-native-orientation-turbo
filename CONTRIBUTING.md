# Contributing

Contributions are always welcome, no matter how large or small!

We want this community to be friendly and respectful to each other. Please follow it in all your interactions with the project. Before contributing, please read the [code of conduct](./CODE_OF_CONDUCT.md).

## Where to send changes

Both release lines receive fixes. Choose the base branch before starting work.

| Change | Pull request target | Release channel |
| --- | --- | --- |
| Stable v3, including CocoaPods and older React Native support | [`v3`](https://github.com/whitestranger7/react-native-orientation-turbo/tree/v3) | npm `latest` |
| v4 beta, including the SwiftPM integration | [`main`](https://github.com/whitestranger7/react-native-orientation-turbo/tree/main) | npm `beta` |

For shared behavior, open a pull request against each affected branch. Link the two pull requests, adapt the fix to each integration and run each branch’s tests. Keep the two package manifests, release tags and native build files separate. Report the installed library version, React Native version and iOS package manager in bug reports.

The development commands below apply to v4 beta on `main`. See the [v3 contributor guide](https://github.com/whitestranger7/react-native-orientation-turbo/blob/v3/CONTRIBUTING.md) for CocoaPods development.

## Prerequisites

This is the toolchain the repository is developed and tested with. It's what you need to work on the library and run the example app. Apps that *use* the library have different (smaller) requirements, see [Requirements](./README.md#requirements) in the README.

| Tool | Version | Notes |
|---|---|---|
| Node.js | v24.19.0 (see [`.nvmrc`](./.nvmrc)) | Any `^22.13`, `^24.3` or `>=26` works for development (required by React Native 0.89); releasing with `yarn release` needs `^22.22.2`, `^24.15` or `>=26` (release-it 21). With [nvm](https://github.com/nvm-sh/nvm): `nvm use` |
| Yarn | 4.19.0 (pinned in `packageManager`) | Enable it with `corepack enable`; don't install Yarn globally |
| Xcode | 26 or newer (tested with 27.1) | Plus iPhone **and** iPad simulators |
| Java | JDK 17 or newer | Android Studio's bundled JDK (JBR, Java 25) works |
| Android SDK | Platform 37, Build-Tools 37.0.0, NDK 28.2.13676358 | Plus emulator images for a phone and a tablet or foldable (API 36+) |

### Check your setup

```sh
node -v                                  # v24.19.0
corepack enable && yarn -v               # 4.x
xcodebuild -version
java -version                            # 17 or newer
```

### Java: point Gradle at a supported JDK

Gradle uses `JAVA_HOME`. The simplest option is Android Studio's bundled JDK:

```sh
export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
```

If Android Studio is installed in `~/Applications`, use that path instead. To use a separately installed JDK 17 just for one build:

```sh
JAVA_HOME=$(/usr/libexec/java_home -v 17) yarn example android
```

An `Unsupported class file major version` error means Gradle is running on a JDK it doesn't support.

On the first build, Gradle may also download a JDK 17 toolchain into `~/.gradle/jdks`, because React Native's Gradle setup asks for one. That's expected; you don't need to install it yourself.

### Android SDK packages

Install them from Android Studio (**Settings → Languages & Frameworks → Android SDK**) or with `sdkmanager`:

```sh
sdkmanager "platforms;android-37" "build-tools;37.0.0" "ndk;28.2.13676358"
```

## Development workflow

This project is a monorepo managed using [Yarn workspaces](https://yarnpkg.com/features/workspaces). It contains the following packages:

- The library package in the root directory.
- An example app in the `example/` directory.

To get started with the project, run `yarn` in the root directory to install the required dependencies for each package:

```sh
yarn
```

> Since the project relies on Yarn workspaces, you cannot use [`npm`](https://github.com/npm/cli) for development.

The [example app](example/) demonstrates usage of the library. You need to run it to test any changes you make.

It is configured to use the local version of the library, so any changes you make to the library's source code will be reflected in the example app. Changes to the library's JavaScript code will be reflected in the example app without a rebuild, but native code changes will require a rebuild of the example app.

On macOS run `yarn example spm` and open `example/ios/OrientationTurboExample.xcodeproj`. The app uses the local SwiftPM package under `ios`. Its Swift API and XCTest suite live in `ios/Native`. The Objective-C++ TurboModule and its Objective-C adapter live in `ios/Bridge`.

To edit the Java or Kotlin files, open `example/android` in Android studio and find the source files at `react-native-orientation-turbo` under `Android`.

You can use various commands from the root directory to work with the project.

To start the packager:

```sh
yarn example start
```

To run the example app on Android:

```sh
yarn example android
```

To run the example app on iOS:

```sh
yarn example ios
```

To run it on an iPad simulator (pick a name from `xcrun simctl list devices available`):

```sh
yarn example ios --simulator "iPad Pro 13-inch (M4)"
```

After changing native dependencies, sync the Swift packages and regenerate the Android codegen output:

```sh
yarn sync
```

To confirm that the app is running with the new architecture, you can check the Metro logs for a message like this:

```sh
Running "OrientationTurboExample" with {"fabric":true,"initialProps":{"concurrentRoot":true},"rootTag":1}
```

Note the `"fabric":true` and `"concurrentRoot":true` properties.

Make sure your code passes TypeScript and ESLint. Run the following to verify:

```sh
yarn typecheck
yarn lint
```

To fix formatting errors, run the following:

```sh
yarn lint --fix
```

Remember to add tests for your change if possible. Run the unit tests by:

```sh
yarn test
```

The native code has unit tests too (orientation mapping, angle zones, direction parsing):

```sh
# Android (JUnit, no emulator needed)
(cd example/android && ./gradlew :react-native-orientation-turbo:testDebugUnitTest)

# iOS XCTest, starting from the repository root
cd ios/Native
xcodebuild test -scheme OrientationTurboCore \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

### Manual testing

For changes to native code, the build setup or the public API, use the example app to test the affected behavior on devices or simulators. Describe what you tested and the results in your pull request.

### Compatibility

Follow the [branch policy](#where-to-send-changes) and test each affected [supported configuration](README.md#compatibility).

The v4 beta requires React Native 0.89.0 or newer and the New Architecture. Keep the public JS and TypeScript API compatible with 0.89.0. Android uses the host's Gradle configuration and supports API 24+. Guard newer platform APIs on both Android and iOS.

The app's SwiftPM graph links the Swift API and Objective-C++ TurboModule through `ios/Package.swift`. React Native resolves the manifest from its generated autolinking directory. The relative references to the app's binaries and codegen package depend on that layout. Open `ios/Native` separately to work on the UIKit implementation without a React Native host.

### Compatibility testing

```sh
scripts/compat-test.sh 0.89.0
scripts/compat-test.sh 0.89.1 --skip-android --ios-smoke
scripts/compat-test.sh 0.89.1 --skip-ios --android-agp9
```

When adding a React Native release, keep the minimum patch in CI and extend the matrix after verifying the CLI, the React peer and the generated Swift package paths. The AGP 9 migration helper targets the 0.89 template specifically.

Community CLI 21.1.2 uses `pod deintegrate` to convert its own iOS template during initialization. The compatibility script removes the leftover template Podfile before installing the local npm archive. It runs the installed CLI twice to check that setup is repeatable, typechecks the consumer and exercises the Jest mock. The iOS check runs SwiftPM update, verifies the autolinked product and generated spec, builds Release and checks the linked TurboModule symbol. The smoke check launches that app without Metro. On Xcode 27.1 the workflow also enables React Native's `RN_STRICT_API=1` for the host and generated code. The verifier checks the project marker and resolves the actual autolinked manifest back to the installed package. The AGP 9 variant enables built-in Kotlin and the new DSL only in the generated Android host.

### Commit message convention

We follow the [conventional commits specification](https://www.conventionalcommits.org/en) for our commit messages:

- `fix`: bug fixes, e.g. fix crash due to deprecated method.
- `feat`: new features, e.g. add new method to the module.
- `refactor`: code refactor, e.g. migrate from class components to hooks.
- `docs`: changes into documentation, e.g. add usage example for the module..
- `test`: adding or updating tests, e.g. add integration tests using detox.
- `chore`: tooling changes, e.g. change CI config.

Our pre-commit hooks verify that your commit message matches this format when committing.

### Linting and tests

[ESLint](https://eslint.org/), [Prettier](https://prettier.io/), [TypeScript](https://www.typescriptlang.org/)

We use [TypeScript](https://www.typescriptlang.org/) for type checking, [ESLint](https://eslint.org/) with [Prettier](https://prettier.io/) for linting and formatting the code, and [Jest](https://jestjs.io/) for testing.

Our pre-commit hooks verify that the linter and tests pass when committing.

### Publishing to npm

Release v3 fixes from the reviewed `v3` commit with `latest`. Release v4 betas from the reviewed `main` commit with `beta`. Merging a pull request does not publish to npm. Keep `publishConfig.tag` and `release-it.npm.tag` set to `beta` throughout the beta period.

Before publishing, check that `CHANGELOG.md` has an entry matching the version in `package.json`. The preview reads that entry. Confirm the npm command includes `--tag beta`. The npm prepublish check rejects a missing or different tag to protect the stable channel.

```sh
yarn release --dry-run
```

When ready to publish, maintainers run `yarn release`. The command uses [release-it](https://github.com/release-it/release-it) with `--no-increment`, so it publishes the exact version in the manifest. For subsequent betas, increment the prerelease number first. Verify both channels with `npm view react-native-orientation-turbo dist-tags`. GitHub releases are manual. Mark any v4 beta as a pre-release and keep v3 as the latest stable release.

### Scripts

The `package.json` file contains various scripts for common tasks:

- `yarn`: setup project by installing dependencies.
- `yarn typecheck`: type-check files with TypeScript.
- `yarn lint`: lint files with ESLint.
- `yarn test`: run unit tests with Jest.
- `yarn example start`: start the Metro server for the example app.
- `yarn example android`: run the example app on Android.
- `yarn example ios`: run the example app on iOS.
- `yarn sync`: install dependencies, sync React Native Swift packages and regenerate the Android codegen output.

### Sending a pull request

> **Working on your first pull request?** You can learn how from this _free_ series: [How to Contribute to an Open Source Project on GitHub](https://app.egghead.io/playlists/how-to-contribute-to-an-open-source-project-on-github).

When you're sending a pull request:

- Prefer small pull requests focused on one change.
- Verify that linters and tests are passing.
- Review the documentation to make sure it looks good.
- Follow the [pull request template](.github/pull_request_template.md) when opening a pull request. It includes the example app and [compatibility](#compatibility) checklists.
- For pull requests that change the API or implementation, discuss with maintainers first by opening an issue.
