#!/usr/bin/env node
/*
 * tck-fetch - the DMN TCK at the commit of .github/tck.json, checked and
 * unpacked into a folder that git ignores (default node/tck).
 *
 * The TCK (https://github.com/dmn-tck/tck, Apache 2.0) is never committed
 * here. This script fetches the one commit named in .github/tck.json, writes
 * the folder TestCases of it as a tar with `git archive` - the same bytes
 * for the same commit, wherever it runs - checks the sha256 of that archive
 * against the one in .github/tck.json and unpacks it. A folder that already
 * holds the commit is kept.
 *
 *   node .github/scripts/tck-fetch.mjs [folder]
 *
 * To move to another commit: run it with --pin <commit>, which prints the
 * sha256 to write into .github/tck.json beside the commit.
 */
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const config = JSON.parse(fs.readFileSync(path.join(ROOT, '.github', 'tck.json'), 'utf8'));
const args = process.argv.slice(2);
const pin = args.includes('--pin') ? args[args.indexOf('--pin') + 1] : null;
const commit = pin ?? config.commit;
const folder = path.resolve(args.find((a, i) => !a.startsWith('--') && args[i - 1] !== '--pin') ?? path.join(ROOT, 'node', 'tck'));
const marker = path.join(folder, '.commit');

if (!pin && fs.existsSync(marker) && fs.readFileSync(marker, 'utf8').trim() === commit) {
  console.log(`tck-fetch: ${folder} holds ${commit}`);
  process.exit(0);
}

const git = (cwd, ...a) => execFileSync('git', a, { cwd, stdio: ['ignore', 'pipe', 'inherit'], maxBuffer: 1 << 30 });
const work = fs.mkdtempSync(path.join(os.tmpdir(), 'tck-'));
try {
  git(work, 'init', '-q');
  git(work, 'remote', 'add', 'origin', config.repository);
  git(work, 'fetch', '-q', '--depth', '1', 'origin', commit);
  const archive = git(work, 'archive', '--format=tar', commit, 'TestCases');
  const sha256 = crypto.createHash('sha256').update(archive).digest('hex');
  if (pin) {
    console.log(`tck-fetch: commit ${commit}, sha256 ${sha256}`);
    process.exit(0);
  }
  if (sha256 !== config.sha256) {
    console.error(`tck-fetch: the archive of ${commit} has the sha256 ${sha256}, .github/tck.json says ${config.sha256}`);
    process.exit(1);
  }
  fs.rmSync(folder, { recursive: true, force: true });
  fs.mkdirSync(folder, { recursive: true });
  const tar = path.join(work, 'tck.tar');
  fs.writeFileSync(tar, archive);
  execFileSync('tar', ['-xf', tar, '-C', folder]);
  fs.writeFileSync(marker, `${commit}\n`);
  console.log(`tck-fetch: ${commit} (sha256 ${sha256}) in ${folder}`);
} finally {
  fs.rmSync(work, { recursive: true, force: true });
}
