// Builds every theme × every platform.  Usage: `npm run build`
import StyleDictionary from 'style-dictionary';
import { ROOT, THEMES, DEFAULT_THEME, layersFor } from './config.mjs';
import { platforms } from './platforms/index.mjs';
import { isCore, isThemed } from './lib/tokens.mjs';

process.chdir(ROOT);

const hooks = { formats: {}, transforms: {} };
for (const p of platforms) {
  for (const kind of Object.keys(hooks)) {
    for (const [name, impl] of Object.entries(p.hooks?.[kind] ?? {})) {
      if (hooks[kind][name]) throw new Error(`Duplicate ${kind.slice(0, -1)} "${name}" (platform ${p.name})`);
      hooks[kind][name] = impl;
    }
  }
}

const isRef = (v) => typeof v === 'string' && /^\{[^{}]+\}$/.test(v.trim());
/** Semantic/theme tokens must be pure references, so brand values live only in tokens/core. */
function validate(theme, allTokens) {
  const errors = [];
  for (const t of allTokens) {
    if (isCore(t)) continue;
    const v = t.original.$value;
    const ok = v && typeof v === 'object' && !Array.isArray(v) ? Object.values(v).every(isRef) : isRef(v);
    if (!ok) errors.push(`  ${t.path.join('.')} (${t.filePath}) = ${JSON.stringify(v)}`);
  }
  if (errors.length) {
    throw new Error(`[${theme}] Semantic/theme tokens must reference core tokens ({core.x.y}), found literals:\n${errors.join('\n')}`);
  }
}

const themedNames = {};
for (const theme of THEMES) {
  const isDefault = theme === DEFAULT_THEME;
  const { include, source } = layersFor({ theme });

  const base = new StyleDictionary({
    include, source, hooks,
    log: { verbosity: 'default', warnings: 'error' },
    platforms: { _scan: {} },
  });
  const { allTokens } = await base.getPlatformTokens('_scan');
  validate(theme, allTokens);

  // Every theme must define exactly the same themed tokens (themes override, never add/remove).
  themedNames[theme] = allTokens.filter(isThemed).map((t) => t.path.join('.')).join('|');
  if (themedNames[theme] !== themedNames[DEFAULT_THEME]) {
    throw new Error(`Theme "${theme}" defines a different set of themed tokens than "${DEFAULT_THEME}". Themes may only override existing semantic tokens.`);
  }

  const ctx = { theme, themes: THEMES, isDefault, tokens: allTokens };
  const sd = await base.extend({
    // Default name transform keeps Style Dictionary's collision check meaningful; generators
    // compute their own identifiers via build/lib/tokens.mjs.
    platforms: Object.fromEntries(platforms.map((p) => [p.name, { transforms: ['name/camel'], ...p.platform(ctx) }])),
  });
  console.log(`\n=== theme: ${theme} ===`);
  for (const p of platforms) {
    if (!sd.platforms[p.name].files?.length) continue;
    await sd.buildPlatform(p.name);
  }
}
console.log(`\nBuilt ${THEMES.length} theme(s) × ${platforms.length} platform(s).`);
