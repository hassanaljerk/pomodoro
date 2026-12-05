#!/usr/bin/env node
/**
 * CLI entry point: argument parsing, help/version and command dispatch.
 *
 * `run()` is exported and takes injectable output streams so it can be tested
 * without spawning a process.
 */
import { pathToFileURL } from 'node:url';
import pkg from '../package.json' with { type: 'json' };
import { loadConfig } from './config.js';

export const VERSION = pkg.version;

/** Commands are registered here. Timer/task/log commands land in later tasks. */
export const COMMANDS = Object.freeze({
  config: {
    usage: 'config',
    summary: 'Show effective configuration and file paths',
    run: ({ config, out }) => {
      const rows = [
        ['focus', `${config.focusMinutes} min`],
        ['short break', `${config.shortBreakMinutes} min`],
        ['long break', `${config.longBreakMinutes} min`],
        ['long break every', `${config.longBreakEvery} focus sessions`],
        ['auto start next', config.autoStartNext ? 'yes' : 'no'],
        ['notifications', config.notifications ? 'yes' : 'no'],
        ['data dir', config.dataDir],
        ['database', config.dbPath],
      ];
      const width = Math.max(...rows.map(([k]) => k.length));
      out(rows.map(([k, v]) => `  ${k.padEnd(width)}  ${v}`).join('\n') + '\n');
      return 0;
    },
  },
});

export function helpText() {
  const lines = [
    'pomo — a small Pomodoro timer for the terminal',
    '',
    'Usage: pomo <command> [options]',
    '',
    'Commands:',
  ];
  for (const [name, cmd] of Object.entries(COMMANDS)) {
    lines.push(`  ${name.padEnd(12)} ${cmd.summary}`);
  }
  lines.push(
    '  help         Show this help',
    '  version      Show the version',
    '',
    'Configuration is read from POMODORO_* environment variables;',
    'run `pomo config` to see the effective values.',
  );
  return lines.join('\n') + '\n';
}

/**
 * Runs one CLI invocation.
 * @param {string[]} argv arguments without `node` and the script path
 * @param {{out:(s:string)=>void, err:(s:string)=>void}} [io]
 * @returns {number} process exit code
 */
export function run(argv, io = defaultIO()) {
  const [first, ...rest] = argv;

  if (!first || first === 'help' || first === '--help' || first === '-h') {
    io.out(helpText());
    return 0;
  }
  if (first === '--version' || first === '-v' || first === 'version') {
    io.out(`pomo ${VERSION}\n`);
    return 0;
  }

  const command = COMMANDS[first];
  if (!command) {
    io.err(`pomo: unknown command "${first}"\n`);
    io.err('Run `pomo help` to see available commands.\n');
    return 2;
  }

  return command.run({ args: rest, config: loadConfig(), out: io.out, err: io.err });
}

function defaultIO() {
  return {
    out: (s) => process.stdout.write(s),
    err: (s) => process.stderr.write(s),
  };
}

const invokedDirectly = process.argv[1]
  && import.meta.url === pathToFileURL(process.argv[1]).href;

if (invokedDirectly) {
  process.exitCode = run(process.argv.slice(2));
}
