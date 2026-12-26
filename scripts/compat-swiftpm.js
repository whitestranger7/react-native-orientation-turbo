'use strict';

// Run in the generated app. A successful Xcode build alone does not establish
// which library the consumer linked, or whether the CLI silently skipped it.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const library = 'react-native-orientation-turbo';
const root = path.resolve('node_modules', library);
const generated = 'ios/build/generated';
const autolinking = `${generated}/autolinking`;
const read = (file) => fs.readFileSync(file, 'utf8');
const config = JSON.parse(read(`${autolinking}/autolinking.json`));

assert.equal(config.project.ios.buildSystem, 'spm');
if (process.env.RN_STRICT_API === '1') {
  const marker = JSON.parse(read('ios/CompatApp.xcodeproj/.spm-injected.json'));
  assert.ok(marker.cxxApiDefines.includes('RN_STRICT_API'));
}
assert.ok(
  config.dependencies[library]?.platforms.ios,
  'Missing iOS dependency'
);
for (const file of ['Pods', 'Podfile', 'Podfile.lock']) {
  assert.ok(!fs.existsSync(`ios/${file}`), `Unexpected ios/${file}`);
}
assert.doesNotMatch(
  read('ios/CompatApp.xcodeproj/project.pbxproj'),
  /Pods-CompatApp|\[CP\]|libPods|Pods_CompatApp/
);
assert.ok(!fs.readdirSync(root).some((file) => file.endsWith('.podspec')));
assert.equal(
  fs.realpathSync(`${autolinking}/libs/OrientationTurbo/Package.swift`),
  fs.realpathSync(path.join(root, 'ios/Package.swift')),
  'Autolinking must use the Swift package shipped in the npm archive'
);
assert.match(
  read(`${autolinking}/Package.swift`),
  /\.product\(name: "OrientationTurbo", package: "OrientationTurbo"\)/
);
assert.ok(
  fs.existsSync(
    `${generated}/ios/ReactCodegen/OrientationTurboSpec/OrientationTurboSpec.h`
  ),
  'Missing generated TurboModule spec'
);
console.log(
  'Verified the installed OrientationTurbo Swift package and generated spec.'
);
