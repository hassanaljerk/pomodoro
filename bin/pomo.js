#!/usr/bin/env node
/** Thin executable wrapper so the CLI can be run as `pomo` when linked. */
import { run } from '../src/main.js';

process.exitCode = run(process.argv.slice(2));
