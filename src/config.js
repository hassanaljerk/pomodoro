/**
 * Single source of truth for configuration.
 *
 * Nothing else in the app should read `process.env` or hard-code a duration or
 * a path — everything is resolved here so behaviour stays predictable and the
 * UI layer stays replaceable.
 */
import os from 'node:os';
import path from 'node:path';

export const APP_NAME = 'pomo';

/** Built-in defaults. Frozen so callers cannot mutate shared state. */
export const DEFAULT_CONFIG = Object.freeze({
  focusMinutes: 25,
  shortBreakMinutes: 5,
  longBreakMinutes: 15,
  longBreakEvery: 4,
  autoStartNext: false,
  notifications: true,
});

const MINUTES_MAX = 720;
const MAX_LONG_BREAK_EVERY = 12;

/**
 * Env var -> { key, kind, min, max }.
 * One table drives both parsing and the `pomo config` listing.
 */
export const ENV_VARS = Object.freeze({
  POMODORO_FOCUS_MINUTES: { key: 'focusMinutes', kind: 'int', min: 1, max: MINUTES_MAX },
  POMODORO_SHORT_BREAK_MINUTES: { key: 'shortBreakMinutes', kind: 'int', min: 1, max: MINUTES_MAX },
  POMODORO_LONG_BREAK_MINUTES: { key: 'longBreakMinutes', kind: 'int', min: 1, max: MINUTES_MAX },
  POMODORO_LONG_BREAK_EVERY: { key: 'longBreakEvery', kind: 'int', min: 1, max: MAX_LONG_BREAK_EVERY },
  POMODORO_AUTO_START: { key: 'autoStartNext', kind: 'bool' },
  POMODORO_NOTIFY: { key: 'notifications', kind: 'bool' },
});

/** Accepts 1/0, true/false, yes/no, on/off (case-insensitive). */
export function parseBool(value, fallback) {
  if (value === undefined || value === null || String(value).trim() === '') return fallback;
  const v = String(value).trim().toLowerCase();
  if (['1', 'true', 'yes', 'on'].includes(v)) return true;
  if (['0', 'false', 'no', 'off'].includes(v)) return false;
  return fallback;
}

/**
 * Parses an integer env value inside [min, max].
 * Invalid or out-of-range values fall back to the default instead of throwing:
 * a typo in a shell profile must never make the app unusable.
 */
export function parseIntInRange(value, fallback, min, max) {
  if (value === undefined || value === null || String(value).trim() === '') return fallback;
  const n = Number(String(value).trim());
  if (!Number.isInteger(n) || n < min || n > max) return fallback;
  return n;
}

/**
 * Resolves the data directory.
 * Priority: POMODORO_HOME > XDG_DATA_HOME/pomodoro > ~/.local/share/pomodoro
 */
export function resolveDataDir(env = process.env) {
  const home = env.POMODORO_HOME && env.POMODORO_HOME.trim();
  if (home) return path.resolve(home);

  const xdg = env.XDG_DATA_HOME && env.XDG_DATA_HOME.trim();
  const base = xdg ? path.resolve(xdg) : path.join(os.homedir(), '.local', 'share');
  return path.join(base, 'pomodoro');
}

/**
 * Builds the effective configuration from defaults + env overrides.
 * @param {Record<string, string|undefined>} [env]
 * @returns {{focusMinutes:number, shortBreakMinutes:number, longBreakMinutes:number,
 *            longBreakEvery:number, autoStartNext:boolean, notifications:boolean,
 *            dataDir:string, dbPath:string, statePath:string}}
 */
export function loadConfig(env = process.env) {
  const cfg = { ...DEFAULT_CONFIG };

  for (const [envName, spec] of Object.entries(ENV_VARS)) {
    const raw = env[envName];
    cfg[spec.key] = spec.kind === 'int'
      ? parseIntInRange(raw, DEFAULT_CONFIG[spec.key], spec.min, spec.max)
      : parseBool(raw, DEFAULT_CONFIG[spec.key]);
  }

  const dataDir = resolveDataDir(env);
  return {
    ...cfg,
    dataDir,
    dbPath: path.join(dataDir, 'pomodoro.db'),
    statePath: path.join(dataDir, 'timer-state.json'),
  };
}
