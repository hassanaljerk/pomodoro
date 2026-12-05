import test from 'node:test';
import assert from 'node:assert/strict';
import { run, VERSION } from '../src/main.js';

/** Collects everything written through an io stream. */
function capture() {
  const out = [];
  const err = [];
  return {
    io: { out: (s) => out.push(s), err: (s) => err.push(s) },
    stdout: () => out.join(''),
    stderr: () => err.join(''),
  };
}

test('--version prints the package version', () => {
  const c = capture();
  assert.equal(run(['--version'], c.io), 0);
  assert.equal(c.stdout().trim(), `pomo ${VERSION}`);
});

test('no arguments shows help and exits 0', () => {
  const c = capture();
  assert.equal(run([], c.io), 0);
  assert.match(c.stdout(), /Usage: pomo <command>/);
  assert.match(c.stdout(), /config/);
});

test('unknown command exits 2 with a hint', () => {
  const c = capture();
  assert.equal(run(['nope'], c.io), 2);
  assert.match(c.stderr(), /unknown command "nope"/);
  assert.match(c.stderr(), /pomo help/);
});

test('config command prints effective settings and paths', () => {
  const c = capture();
  const saved = process.env.POMODORO_HOME;
  process.env.POMODORO_HOME = '/tmp/pomo-cli-test';
  try {
    assert.equal(run(['config'], c.io), 0);
  } finally {
    if (saved === undefined) delete process.env.POMODORO_HOME;
    else process.env.POMODORO_HOME = saved;
  }
  const text = c.stdout();
  assert.match(text, /25 min/);
  assert.match(text, /long break every\s+4 focus sessions/);
  assert.match(text, /\/tmp\/pomo-cli-test/);
});
