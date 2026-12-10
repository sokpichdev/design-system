// Removes every generated directory declared by the platform modules.  Usage: `npm run clean`
import { rmSync } from 'node:fs';
import path from 'node:path';
import { ROOT } from './config.mjs';
import { platforms } from './platforms/index.mjs';

for (const p of platforms) {
  for (const out of p.outputs ?? []) {
    rmSync(path.join(ROOT, out), { recursive: true, force: true });
    console.log(`removed ${out}`);
  }
}
console.log('\nGenerated sources removed. `swift build` and `flutter analyze/test` will FAIL until you run `npm run build`.');
