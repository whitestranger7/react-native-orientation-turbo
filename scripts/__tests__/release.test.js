const manifest = require('../../package.json');

it('keeps v4 beta releases off the stable npm channel', () => {
  expect(manifest.version).toMatch(/^4\.\d+\.\d+-beta\.\d+$/);
  expect(manifest.publishConfig.tag).toBe('beta');
  expect(manifest['release-it'].npm.tag).toBe('beta');
  expect(manifest['release-it'].github.release).toBe(false);
  expect(manifest.scripts.release).toBe('release-it --no-increment');
});
