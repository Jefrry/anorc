import { copyFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { build } from 'esbuild';

const require = createRequire(import.meta.url);
const assets = new URL('../theme/assets/', import.meta.url);
const dist = new URL('dist/', assets);

await build({
  entryPoints: [fileURLToPath(new URL('publication-code.js', assets))],
  outfile: fileURLToPath(new URL('publication-code.js', dist)),
  alias: { 'highlight.js': require.resolve('highlight.js') },
  bundle: true,
  minify: true,
  target: 'es2020',
});
await copyFile(
  require.resolve('highlight.js/LICENSE'),
  new URL('highlight.js-LICENSE.txt', dist),
);
