const path = require('path');
const { spawnSync } = require('child_process');

const script = path.resolve(__dirname, '../compat-gradle-retry.sh');
const lookup =
  "Plugin Repositories (could not resolve plugin artifact 'org.gradle.toolchains.foojay-resolver-convention:org.gradle.toolchains.foojay-resolver-convention.gradle.plugin:1.0.0')";

function run(...outcomes) {
  // Use one result per attempt and record delays without waiting in the test.
  return spawnSync(
    'bash',
    [
      '-c',
      `
        sleep() { echo "delay $1"; }
        build() {
          read -r result || exit 99
          echo "$result" >&2
          if [[ "$result" != success ]]; then exit 7; fi
        }
        source "$1" build
      `,
      'test',
      script,
    ],
    { encoding: 'utf8', input: outcomes.join('\n') + '\n' }
  );
}

it('retries a Foojay lookup and retains the failed attempt in the log', () => {
  const result = run(lookup, 'success');
  expect(result.status).toBe(0);
  expect(result.stdout).toBe(`${lookup}\ndelay 10\nsuccess\n`);
});

it('fails after three unsuccessful attempts', () => {
  const result = run(lookup, lookup, lookup, 'success');
  expect(result.status).toBe(7);
  expect(result.stdout).toBe(
    `${lookup}\ndelay 10\n${lookup}\ndelay 30\n${lookup}\n`
  );
});

it('stops immediately on a compile failure even after a retry', () => {
  const result = run(lookup, 'Compilation failed', 'success');
  expect(result.status).toBe(7);
  expect(result.stdout).toBe(`${lookup}\ndelay 10\nCompilation failed\n`);
});
