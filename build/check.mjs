// `npm run check`: rebuild and fail if any generated file differs from what is committed.
import { execFileSync } from 'node:child_process';
import { ROOT } from './config.mjs';
import { platforms } from './platforms/index.mjs';

const run = (cmd, args, opts = {}) => execFileSync(cmd, args, { cwd: ROOT, encoding: 'utf8', ...opts });

run('node', ['build/build.mjs'], { stdio: 'inherit' });
const outputs = platforms.flatMap((p) => p.outputs ?? []);
const status = run('git', ['status', '--porcelain', '--untracked-files=all', '--', ...outputs]).trim();
if (status) {
  console.error('\n✘ Generated files are out of date. Run `npm run build` and commit the result:\n');
  console.error(status);
  console.error(run('git', ['--no-pager', 'diff', '--stat', '--', ...outputs]));
  process.exit(1);
}
console.log('\n✔ Generated files are up to date.');
