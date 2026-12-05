import test from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import {
  DEFAULT_CONFIG,
  loadConfig,
  parseBool,
  parseIntInRange,
  resolveDataDir,
} from '../src/config.js';

test('defaults are used when the environment is empty', () => {
  const cfg = loadConfig({});
  assert.equal(cfg.focusMinutes, 25);
  assert.equal(cfg.shortBreakMinutes, 5);
  assert.equal(cfg.longBreakMinutes, 15);
  assert.equal(cfg.longBreakEvery, 4);
  assert.equal(cfg.autoStartNext, false);
  assert.equal(cfg.notifications, true);
});

test('env overrides replace defaults', () => {
  const cfg = loadConfig({
    POMODORO_FOCUS_MINUTES: '50',
    POMODORO_SHORT_BREAK_MINUTES: '10',
    POMODORO_LONG_BREAK_MINUTES: '30',
    POMODORO_LONG_BREAK_EVERY: '3',
    POMODORO_AUTO_START: 'true',
    POMODORO_NOTIFY: 'off',
  });
  assert.equal(cfg.focusMinutes, 50);
  assert.equal(cfg.shortBreakMinutes, 10);
  assert.equal(cfg.longBreakMinutes, 30);
  assert.equal(cfg.longBreakEvery, 3);
  assert.equal(cfg.autoStartNext, true);
  assert.equal(cfg.notifications, false);
});

test('invalid and out-of-range values fall back to defaults', () => {
  const cfg = loadConfig({
    POMODORO_FOCUS_MINUTES: 'abc',
    POMODORO_SHORT_BREAK_MINUTES: '0',
    POMODORO_LONG_BREAK_MINUTES: '9999',
    POMODORO_LONG_BREAK_EVERY: '1.5',
    POMODORO_AUTO_START: 'maybe',
  });
  assert.equal(cfg.focusMinutes, DEFAULT_CONFIG.focusMinutes);
  assert.equal(cfg.shortBreakMinutes, DEFAULT_CONFIG.shortBreakMinutes);
  assert.equal(cfg.longBreakMinutes, DEFAULT_CONFIG.longBreakMinutes);
  assert.equal(cfg.longBreakEvery, DEFAULT_CONFIG.longBreakEvery);
  assert.equal(cfg.autoStartNext, DEFAULT_CONFIG.autoStartNext);
});

test('POMODORO_HOME wins over XDG_DATA_HOME', () => {
  const home = path.resolve('/tmp/pomo-home');
  assert.equal(resolveDataDir({ POMODORO_HOME: home, XDG_DATA_HOME: '/tmp/xdg' }), home);
});

test('XDG_DATA_HOME is honoured when POMODORO_HOME is unset', () => {
  const dir = resolveDataDir({ XDG_DATA_HOME: path.resolve('/tmp/xdg') });
  assert.equal(dir, path.join(path.resolve('/tmp/xdg'), 'pomodoro'));
});

test('db and state paths live inside the data dir', () => {
  const cfg = loadConfig({ POMODORO_HOME: path.resolve('/tmp/pomo-data') });
  assert.equal(path.dirname(cfg.dbPath), cfg.dataDir);
  assert.equal(path.dirname(cfg.statePath), cfg.dataDir);
  assert.match(path.basename(cfg.dbPath), /\.db$/);
});

test('parseBool understands the documented spellings', () => {
  assert.equal(parseBool('YES', false), true);
  assert.equal(parseBool('on', false), true);
  assert.equal(parseBool('0', true), false);
  assert.equal(parseBool('off', true), false);
  assert.equal(parseBool('', true), true);
  assert.equal(parseBool(undefined, false), false);
});

test('parseIntInRange rejects non-integers', () => {
  assert.equal(parseIntInRange('25', 1, 1, 60), 25);
  assert.equal(parseIntInRange('25.5', 1, 1, 60), 1);
  assert.equal(parseIntInRange('61', 1, 1, 60), 1);
  assert.equal(parseIntInRange('-3', 1, 1, 60), 1);
});
