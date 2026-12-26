## Summary

<!-- What does this change and why? -->

## Related issues

<!-- e.g. Closes #123 / Refs #456 -->

## Platforms

- [ ] iOS
- [ ] Android
- [ ] JavaScript / TypeScript only

## Checklist

- [ ] `yarn lint`, `yarn typecheck` and `yarn test` pass
- [ ] **Example app updated** for this change (new/changed API, scenario to reproduce the fix) and it builds on iOS + Android (CI `build-ios` / `build-android` green)
- [ ] **Checked the supported line** (v4 beta with React Native 0.89+ and SwiftPM only, v3 with CocoaPods only), following the [compatibility rules](https://github.com/whitestranger7/react-native-orientation-turbo/blob/v4/CONTRIBUTING.md#compatibility) (no newer RN APIs, new OS APIs guarded, packed library links and launches in a SwiftPM app)
- [ ] Tested the affected behavior in the example app and described the devices and results in this PR
- [ ] Updated the README and relevant guides in `docs/`
- [ ] Breaking change? Commit marked with `!` and described in `docs/MIGRATION.md`
