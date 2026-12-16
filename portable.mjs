import { build } from 'vite';
import { readFileSync, writeFileSync } from 'node:fs';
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
writeFileSync(
  process.argv[2] || 'Eggbound.html',
  readFileSync('index.html', 'utf8').replace('src="/src/arena.ts">', () => '>' + js)
);
