// One semver version for ALL platforms.
//   node build/version.mjs set 1.2.0     -> writes every manifest below (root, Flutter, React Native)
//   node build/version.mjs check v1.2.0  -> fails if any manifest differs from the tag (used by CI on release)
// SwiftPM has no version field: the git tag IS the Swift package version.
import { readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { ROOT } from './config.mjs';

const manifests = {
  'package.json': {
    read: (s) => JSON.parse(s).version,
    write: (s, v) => s.replace(/("version":\s*")[^"]+(")/, `$1${v}$2`),
  },
  'packages/flutter/pubspec.yaml': {
    read: (s) => /^version:\s*(\S+)/m.exec(s)[1],
    write: (s, v) => s.replace(/^version:\s*\S+/m, `version: ${v}`),
  },
  'packages/react-native/package.json': {
    read: (s) => JSON.parse(s).version,
    write: (s, v) => s.replace(/("version":\s*")[^"]+(")/, `$1${v}$2`),
  },
  // The lockfile repeats the package version (top level + packages[""]); keep it in sync for `npm ci`.
  'packages/react-native/package-lock.json': {
    read: (s) => JSON.parse(s).version,
    write: (s, v) => {
      const lock = JSON.parse(s);
      lock.version = v;
      lock.packages[''].version = v;
      return `${JSON.stringify(lock, null, 2)}\n`;
    },
  },
};

const [cmd, arg] = process.argv.slice(2);
const version = String(arg ?? '').replace(/^v/, '');
if (!/^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$/.test(version)) {
  console.error('usage: node build/version.mjs <set|check> <x.y.z>');
  process.exit(2);
}

let ok = true;
for (const [file, m] of Object.entries(manifests)) {
  const p = path.join(ROOT, file);
  const src = readFileSync(p, 'utf8');
  if (cmd === 'set') {
    writeFileSync(p, m.write(src, version));
    console.log(`${file} -> ${version}`);
  } else {
    const current = m.read(src);
    if (current !== version) {
      ok = false;
      console.error(`✘ ${file} has ${current}, tag is ${version}`);
    }
  }
}
if (!ok) process.exit(1);
if (cmd === 'check') console.log(`✔ all manifests at ${version}`);
