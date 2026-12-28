const manifest = require('../../package.json');

it('keeps v4 beta releases off the stable npm channel', () => {
  expect(manifest.version).toMatch(/^4\.\d+\.\d+-beta\.\d+$/);
  expect(manifest.publishConfig.tag).toBe('beta');
  expect(manifest['release-it'].npm.tag).toBe('beta');
  expect(manifest['release-it'].github.release).toBe(false);
  expect(manifest.scripts.release).toBe('release-it --no-increment');
});

it('previews only the changelog entry for the package version', () => {
  const { execFileSync } = require('node:child_process');
  const notes = execFileSync(
    process.execPath,
    [require.resolve('../release-notes')],
    {
      encoding: 'utf8',
    }
  );
  expect(notes.match(/^## .+$/gm)).toEqual([
    expect.stringContaining(`[${manifest.version}]`),
  ]);
  const changelog = require('node:fs').readFileSync(
    require.resolve('../../CHANGELOG.md'),
    'utf8'
  );
  expect(changelog).toContain(notes.trim());
});

it.each([undefined, 'latest', 'next', 'beta'])(
  'checks the npm tag before publishing (%s)',
  (tag) => {
    const { spawnSync } = require('node:child_process');
    const result = spawnSync(
      process.execPath,
      [require.resolve('../verify-beta')],
      {
        env: { ...process.env, npm_config_tag: tag },
        encoding: 'utf8',
      }
    );
    if (tag === 'beta') {
      expect(result.status).toBe(0);
    } else {
      expect(result.status).toBe(1);
      expect(result.stderr).toContain('--tag beta');
    }
  }
);
