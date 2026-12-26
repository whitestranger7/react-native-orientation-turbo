'use strict';

const { version, publishConfig } = require('../package.json');

if (
  !/^4\.\d+\.\d+-beta\.\d+$/.test(version) ||
  publishConfig.tag !== 'beta' ||
  process.env.npm_config_tag !== 'beta'
) {
  throw new Error(
    'Use yarn release, which passes --tag beta to npm. The latest tag belongs to stable v3.'
  );
}
