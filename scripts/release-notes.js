'use strict';

const fs = require('node:fs');
const path = require('node:path');
const { version } = require('../package.json');

// The stable and beta branches share tags, so use the reviewed notes for
// the exact package version instead of inferring a range from Git history.
const changelog = fs.readFileSync(
  path.join(__dirname, '../CHANGELOG.md'),
  'utf8'
);
const entry = changelog
  .split(/^## /m)
  .find((section) => section.startsWith(`[${version}]`));

if (!entry?.split('\n').slice(1).join('\n').trim()) {
  throw new Error(`Missing release notes for ${version} in CHANGELOG.md`);
}
console.log(`## ${entry.trim()}`);
