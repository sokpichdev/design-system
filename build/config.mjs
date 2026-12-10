// Central build configuration. Platforms are registered in build/platforms/index.mjs.
import { readdirSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

export const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
export const TOKENS_DIR = path.join(ROOT, 'tokens');

const listDirs = (dir) =>
  existsSync(dir)
    ? readdirSync(dir, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name).sort()
    : [];

/** Theme that semantic/ defaults represent; emitted first and used for theme-independent files. */
export const DEFAULT_THEME = 'light';

/** Every folder in tokens/themes/ is a theme. Default theme first, others alphabetically. */
export const THEMES = [DEFAULT_THEME, ...listDirs(path.join(TOKENS_DIR, 'themes')).filter((t) => t !== DEFAULT_THEME)];

/**
 * Top-level semantic categories whose values may differ per theme. Tokens in these categories are
 * emitted once per theme; everything else is emitted once (from the default theme pass).
 */
export const THEMED_CATEGORIES = ['color'];

/**
 * FUTURE: brands. Add tokens/brands/<name>/{core,themes/<theme>}/ and loop over BRANDS in build.mjs.
 * Layer order (later wins): core -> brand core -> semantic -> theme -> brand theme.
 */
export const BRANDS = listDirs(path.join(TOKENS_DIR, 'brands'));

/** Token source layers for one build pass. `include` = base, `source` = overrides (no collision warnings). */
export function layersFor({ theme, brand = null }) {
  const include = [
    'tokens/core/**/*.json',
    ...(brand ? [`tokens/brands/${brand}/core/**/*.json`] : []),
    'tokens/semantic/**/*.json',
  ];
  const source = [
    `tokens/themes/${theme}/**/*.json`,
    ...(brand ? [`tokens/brands/${brand}/themes/${theme}/**/*.json`] : []),
  ];
  return { include, source };
}
