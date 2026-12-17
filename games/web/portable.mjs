import { build } from 'vite';
import { readFileSync, writeFileSync } from 'node:fs';
export async function portable() {
  const result = await build({
    configFile: false,
    build: {
      write: false,
      assetsInlineLimit: Infinity,
      target: 'es2022',
      rollupOptions: { input: 'src/arena.ts', output: { inlineDynamicImports: true } },
    },
  });
  const js = result.output[0].code.replaceAll('</script', '<\\/script');
  return readFileSync('index.html', 'utf8').replace('src="/src/arena.ts">', () => '>' + js);
}
import { pathToFileURL } from 'node:url';
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href)
  writeFileSync(process.argv[2] || 'Eggbound.html', await portable());
