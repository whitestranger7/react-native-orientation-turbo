#!/usr/bin/env bash
#
# Consumer compatibility test: builds a fresh React Native app with the packed library,
# exactly as a consumer would install it.
#
# Usage:
#   scripts/compat-test.sh <react-native-version> [--work-dir <dir>] [--skip-ios] [--skip-android] [--ios-smoke] [--android-agp9]
#
# Examples:
#   scripts/compat-test.sh 0.89.0
#   scripts/compat-test.sh 0.89.1 --skip-android --ios-smoke
#   scripts/compat-test.sh 0.89.1 --skip-ios --android-agp9
#
# The iOS check builds a SwiftPM Release app from the packed npm library.
# Set COMPAT_JAVA_HOME to select a JDK for Android.
set -uo pipefail

RN_VERSION="${1:-}"
if [[ -z "$RN_VERSION" || "$RN_VERSION" == -* ]]; then
  sed -n '3,15p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
fi
shift

WORK_DIR=""
SKIP_IOS=0
SKIP_ANDROID=0
IOS_SMOKE=0
ANDROID_AGP9=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --work-dir) WORK_DIR="$2"; shift 2 ;;
    --skip-ios) SKIP_IOS=1; shift ;;
    --skip-android) SKIP_ANDROID=1; shift ;;
    --ios-smoke) IOS_SMOKE=1; shift ;;
    --android-agp9) ANDROID_AGP9=1; shift ;;
    *) echo "Unknown option: $1"; exit 2 ;;
  esac
done

if [[ ! "$RN_VERSION" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] ||
  (( BASH_REMATCH[1] == 0 && BASH_REMATCH[2] < 89 )); then
  echo 'Expected a stable React Native version >=0.89.0.' >&2
  exit 2
fi
if (( ANDROID_AGP9 )) && [[ "$RN_VERSION" != 0.89.* ]]; then
  echo '--android-agp9 targets the React Native 0.89.x template.' >&2
  exit 2
fi
if (( ANDROID_AGP9 && SKIP_ANDROID )); then
  echo '--android-agp9 requires an enabled Android build.' >&2
  exit 2
fi
if (( IOS_SMOKE )) && { [[ "$(uname)" != 'Darwin' ]] || (( SKIP_IOS )); }; then
  echo '--ios-smoke requires an enabled iOS build on macOS.' >&2
  exit 2
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="CompatApp"
LABEL="rn-${RN_VERSION}"
(( ANDROID_AGP9 == 1 )) && LABEL="$LABEL-agp9"
WORK_DIR="${WORK_DIR:-${TMPDIR:-/tmp}/orientation-turbo-compat/$LABEL}"
APP_DIR="$WORK_DIR/$APP_NAME"
LOG_DIR="$WORK_DIR/logs"

declare -a RESULTS=()
FAILED=0

log() { printf '\n==> %s\n' "$*"; }
record() { # $1 step, $2 status, $3 log file
  RESULTS+=("$(printf '%-22s %-6s %s' "$1" "$2" "$3")")
  [[ "$2" == "FAIL" ]] && FAILED=1
}
run_step() { # $1 step name, $2.. command
  local name="$1"; shift
  local logfile="$LOG_DIR/$(echo "$name" | tr ' /' '__').log"
  log "$name"
  if "$@" > "$logfile" 2>&1; then
    record "$name" "PASS" "$logfile"
    return 0
  fi
  tail -30 "$logfile"
  record "$name" "FAIL" "$logfile"
  return 1
}
summary() {
  printf '\n==== Compatibility summary: react-native %s ====\n' "$RN_VERSION"
  printf '%s\n' "${RESULTS[@]}"
  (( ANDROID_AGP9 == 1 )) && printf 'Android mode: AGP 9 built-in Kotlin + new DSL\n'
  printf 'Work dir: %s\n' "$WORK_DIR"
  exit "$FAILED"
}
trap summary EXIT

rm -rf "$WORK_DIR"
mkdir -p "$LOG_DIR"

# ---------------------------------------------------------------------------
# 1. Pack the library
# ---------------------------------------------------------------------------
pack_library() {
  cd "$REPO_ROOT" || return 1
  yarn prepare || return 1
  npm pack --ignore-scripts --pack-destination "$WORK_DIR" || return 1
}
run_step "pack library" pack_library || exit 1
TARBALL="$(ls "$WORK_DIR"/react-native-orientation-turbo-*.tgz | head -1)"

# ---------------------------------------------------------------------------
# 2. Create the app and install the tarball
# ---------------------------------------------------------------------------
create_app() {
  cd "$WORK_DIR" || return 1
  local -a init_args=(--pm npm --skip-git-init)
  (( SKIP_IOS == 1 )) && init_args+=(--skip-install)
  npx --yes @react-native-community/cli@21.1.2 init "$APP_NAME" --version "$RN_VERSION" \
    "${init_args[@]}" || return 1
  cd "$APP_DIR" || return 1
  if (( ! SKIP_IOS )) && [[ "$(uname)" == "Darwin" ]]; then
    # CLI init converts its own template. Drop the unused Podfile before
    # installing the library so setup and autolinking both run without it.
    test -f "ios/$APP_NAME.xcodeproj/.spm-injected.json" || {
      echo 'React Native CLI did not initialize a SwiftPM project.' >&2
      return 1
    }
    if [[ -f ios/Podfile ]]; then
      mv ios/Podfile "$WORK_DIR/template-Podfile" || return 1
    fi
  fi
  npm install "$TARBALL" || return 1
  npm ls react react-native react-native-orientation-turbo @react-native/community-cli-plugin --depth=1
}
run_step "create app" create_app || exit 1

# ---------------------------------------------------------------------------
# 3. Native setup (npx react-native-orientation-turbo setup) and a test screen
# ---------------------------------------------------------------------------
apply_setup() {
  cd "$APP_DIR" || return 1
  node - "$APP_DIR" "$APP_NAME" <<'NODE'
const fs = require('fs');
const path = require('path');
const [appDir, appName] = process.argv.slice(2);

// The RN template's glob follows SwiftPM autolinking symlinks into dependency sources.
const tsconfigPath = path.join(appDir, 'tsconfig.json');
const tsconfig = JSON.parse(fs.readFileSync(tsconfigPath, 'utf8'));
tsconfig.exclude = [...(tsconfig.exclude ?? []), 'ios/build'];
fs.writeFileSync(tsconfigPath, JSON.stringify(tsconfig, null, 2));

// JS: a screen that calls every public API
fs.writeFileSync(path.join(appDir, 'App.tsx'), `import { useEffect, useState } from 'react';
import { Text, View } from 'react-native';
import {
  LandscapeDirection,
  Orientation,
  PortraitDirection,
  canLockOrientation,
  getCurrentOrientation,
  getDeviceAutoRotateStatus,
  isLocked,
  lockToLandscape,
  lockToPortrait,
  onLockOrientationChange,
  onOrientationChange,
  startOrientationTracking,
  stopOrientationTracking,
  unlockAllOrientations,
  type DeviceAutoRotateStatus,
  type LockOrientationSubscription,
  type OrientationSubscription,
} from 'react-native-orientation-turbo';

export default function App() {
  const [orientation, setOrientation] = useState<Orientation>(getCurrentOrientation());
  const [lock, setLock] = useState<LockOrientationSubscription | null>(null);

  useEffect(() => {
    startOrientationTracking();
    const orientationSubscription = onOrientationChange((event: OrientationSubscription) => setOrientation(event.orientation));
    const lockSubscription = onLockOrientationChange((event: LockOrientationSubscription) => setLock(event));
    lockToPortrait(PortraitDirection.UP);
    lockToLandscape(LandscapeDirection.LEFT);
    unlockAllOrientations();
    return () => {
      orientationSubscription.remove();
      lockSubscription.remove();
      stopOrientationTracking();
    };
  }, []);

  const autoRotate: DeviceAutoRotateStatus | null = getDeviceAutoRotateStatus();
  return (
    <View style={{ flex: 1, backgroundColor: '#fff', padding: 24, paddingTop: 80 }}>
      <Text style={{ color: '#111', fontSize: 20 }}>Orientation Turbo consumer</Text>
      <Text>orientation: {orientation}</Text>
      <Text>locked: {String(isLocked())} / can lock: {String(canLockOrientation())}</Text>
      <Text>last lock event: {JSON.stringify(lock)}</Text>
      <Text>auto-rotate: {JSON.stringify(autoRotate)}</Text>
    </View>
  );
}
`);
console.log('test screen written');

// Jest: the library's mock via setupFiles, plus a test using the mock's helpers
const jestConfigPath = path.join(appDir, 'jest.config.js');
const jestConfig = fs.readFileSync(jestConfigPath, 'utf8');
const withSetup = jestConfig.replace(
  /(preset:\s*['"][^'"]+['"],?)/,
  "$1\n  setupFiles: ['react-native-orientation-turbo/jest/setup'],"
);
if (withSetup === jestConfig) {
  throw new Error('jest.config.js: no preset found to add setupFiles after');
}
fs.writeFileSync(jestConfigPath, withSetup.replace("'],,", "'],"));
fs.mkdirSync(path.join(appDir, '__tests__'), { recursive: true });
fs.writeFileSync(path.join(appDir, '__tests__', 'Orientation.test.tsx'), `import {
  LandscapeDirection,
  getCurrentOrientation,
  isLocked,
  lockToLandscape,
  onOrientationChange,
  startOrientationTracking,
} from 'react-native-orientation-turbo';
import { __reset, __setDeviceOrientation } from 'react-native-orientation-turbo/jest/mock';

beforeEach(() => __reset());

test('locks through the mock', () => {
  lockToLandscape(LandscapeDirection.LEFT);
  expect(isLocked()).toBe(true);
  expect(getCurrentOrientation()).toBe('LANDSCAPE_LEFT');
  expect(lockToLandscape).toHaveBeenCalledWith('LEFT');
});

test('simulated rotation reaches listeners', () => {
  const listener = jest.fn();
  onOrientationChange(listener);
  startOrientationTracking();
  __setDeviceOrientation('LANDSCAPE_RIGHT');
  expect(listener).toHaveBeenCalledWith({ orientation: 'LANDSCAPE_RIGHT' });
});
`);
console.log('jest setup written');
NODE
  # Fail on a missing npm bin link instead of letting npx fetch the stable CLI.
  local setup_cli="./node_modules/.bin/react-native-orientation-turbo"
  "$setup_cli" setup --lock portrait || return 1
  local preview
  preview="$("$setup_cli" setup --lock portrait --dry-run)" || return 1
  echo "$preview"
  if [[ "$preview" == *"would change"* ]]; then
    echo "Setup did not converge after the first run." >&2
    return 1
  fi
}
run_step "apply setup" apply_setup || exit 1

# ---------------------------------------------------------------------------
# 4. TypeScript: the library's .d.ts against this RN version's types
# ---------------------------------------------------------------------------
run_step "typescript" bash -c "cd '$APP_DIR' && npx tsc --noEmit"

# ---------------------------------------------------------------------------
# 4b. Jest: the app's tests (incl. the template's App.test.tsx) with the library's mock
# ---------------------------------------------------------------------------
run_step "jest" bash -c "cd '$APP_DIR' && npx jest --ci"


# ---------------------------------------------------------------------------
# 5. Android
# ---------------------------------------------------------------------------
configure_android_agp9() {
  node "$REPO_ROOT/scripts/compat-android-agp9.js" "$APP_DIR"
}
build_android() {
  local java_home="${COMPAT_JAVA_HOME:-${JAVA_HOME:-}}"
  echo "JAVA_HOME=$java_home"
  local -a gradle_tasks=(assembleDebug)
  (( ANDROID_AGP9 == 1 )) && gradle_tasks+=(":app:verifyOrientationTurboAgp9")
  cd "$APP_DIR/android" || return 1
  JAVA_HOME="$java_home" bash "$REPO_ROOT/scripts/compat-gradle-retry.sh" \
    ./gradlew "${gradle_tasks[@]}" -PreactNativeArchitectures=arm64-v8a --console=plain
}
if (( SKIP_ANDROID == 0 )); then
  if (( ANDROID_AGP9 == 1 )); then
    run_step "configure android agp9" configure_android_agp9 || exit 1
  fi
  run_step "android build" build_android
fi

# ---------------------------------------------------------------------------
# 6. iOS
# ---------------------------------------------------------------------------
build_ios() {
  cd "$APP_DIR" || return 1
  xcodebuild -version || return 1
  npx react-native spm update --yes || return 1
  node "$REPO_ROOT/scripts/compat-swiftpm.js" || return 1
  xcodebuild -project "ios/$APP_NAME.xcodeproj" -scheme "$APP_NAME" -configuration Release \
    -destination 'generic/platform=iOS Simulator' \
    -derivedDataPath "$WORK_DIR/DerivedData" build || return 1
  nm "$APP_PATH/$APP_NAME" > "$WORK_DIR/symbols.txt" || return 1
  grep -Fq '_OBJC_CLASS_$_OrientationTurboModule' "$WORK_DIR/symbols.txt"
}
if (( SKIP_IOS == 0 )) && [[ "$(uname)" == "Darwin" ]]; then
  APP_PATH="$WORK_DIR/DerivedData/Build/Products/Release-iphonesimulator/$APP_NAME.app"
  if run_step "ios build" build_ios && (( IOS_SMOKE )); then
    run_step "ios launch" bash "$REPO_ROOT/scripts/compat-ios-smoke.sh" "$APP_PATH" "$LOG_DIR"
  fi
fi
