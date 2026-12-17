// Read the live TypeScript project. Only --write touches the Markdown snapshot.
import ts from 'typescript';
import path from 'node:path';
import { writeFileSync } from 'node:fs';

const topics = {
  combat: 'duel resolveContact contact blocked kill shock resolveShock stompPoints',
  flight: 'poll movement drain move walls rig',
  targeting: 'DiveGuide forecast guide projection positionCamera resolveContact',
  camera: 'FollowCamera cameraInput positionCamera recenter',
  egg: 'egg drop steer step hatch livingEgg',
  powers: 'ability cooldown power active equip pickup ready deny decorations drawBadge',
  world: 'terrain valley treasure relics island floor walls blocked',
  rooms: 'Room rooms applyRoom roomInput pairing shareProgress receiveProgress',
  adventure: 'standings goals collection trackAdventure checkpoint results wardrobe gesture',
  persistence: 'checkpoint guestSession saveRound isGuest applyRound recordResult results stats',
  backup: 'migrateGuest makeBackup readBackup mergeBackup exportBackup restoreBackup snapshot',
  bots: 'createRandom simulationSeed move steer duel',
  balance: 'movement contact ability cooldown points egg drain',
  hud: 'draw menu results pause tip drawBadge',
  menus: 'createMenus menu titleScene poll start recordResult pause',
  audio: 'mix wake sound rumble',
  loop: 'frame step draw poll',
};
const [query, target] = process.argv.slice(2);
const help = 'npm run context -- ' + Object.keys(topics).join('|') + ' | impact <symbol>';
if (!query) {
  console.log(help);
  process.exit(0);
}
const config = ts.readConfigFile('tsconfig.json', ts.sys.readFile);
const parsed = ts.parseJsonConfigFileContent(config.config, ts.sys, process.cwd());
const program = ts.createProgram(parsed.fileNames, parsed.options);
const checker = program.getTypeChecker();
const relative = f => path.relative(process.cwd(), f).split(path.sep).join('/');
const files = new Map();
const defs = [];
for (const source of program.getSourceFiles()) {
  const file = relative(source.fileName);
  if (source.isDeclarationFile || !file.startsWith('src/')) continue;
  const line = pos => source.getLineAndCharacterOfPosition(pos).line + 1;
  const deps = new Set();
  files.set(file, { source, line, deps });
  function record(node, name = node.name) {
    if (!name || !ts.isIdentifier(name)) return;
    defs.push({ file, name: name.text, id: checker.getSymbolAtLocation(name),
      node: name, range: line(node.getStart()) + '-' + line(node.end) });
  }
  for (const s of source.statements) {
    if ((ts.isImportDeclaration(s) || ts.isExportDeclaration(s)) && s.moduleSpecifier) {
      const spec = s.moduleSpecifier.text;
      const resolved = ts.resolveModuleName(spec, source.fileName, parsed.options, ts.sys).resolvedModule;
      if (resolved && !resolved.isExternalLibraryImport) deps.add(relative(resolved.resolvedFileName));
    }
    if (ts.isFunctionDeclaration(s) || ts.isClassDeclaration(s)) record(s);
    if (ts.isClassDeclaration(s)) for (const m of s.members) if (ts.isMethodDeclaration(m)) record(m);
    if (ts.isVariableStatement(s)) for (const d of s.declarationList.declarations) record(d);
  }
}

const seen = new Set();
function visit(file) {
  if (seen.has(file) || !files.has(file)) return;
  seen.add(file);
  for (const dep of files.get(file).deps) visit(dep);
}
visit('src/arena.ts');
if (query === '--write') {
  const lines = ['# Mapa de Eggbound', '', 'Generado con `npm run map`. Imports y reexportaciones locales estáticas. Las consultas leen el código actual.', '',
    '`' + help + '`', '', '## Arena y clásico', ''];
  for (const [file, {deps}] of [...files].sort(([a],[b]) => a.localeCompare(b, 'en'))) {
    const short = f => f.replace(/^src\//, '').replace(/\.ts$/, '');
    lines.push('- ' + (seen.has(file) ? 'Arena' : 'Otro') + ' `' + short(file) + '`' +
      (deps.size ? ' → ' + [...deps].map(short).join(', ') : ''));
  }
  lines.push('', '## Funciones de arena.ts', '');
  for (const d of defs) if (d.file === 'src/arena.ts' && ts.isFunctionDeclaration(d.node.parent))
    lines.push('- ' + d.name + ' L' + d.range);
  writeFileSync('docs/REPO_MAP.md', lines.join('\n') + '\n');
  console.log(files.size + ' archivos → docs/REPO_MAP.md');
} else {
  const impact = query === 'impact';
  const names = impact ? [target] : Object.hasOwn(topics, query) ? topics[query].split(' ') : [query];
  const topic = Object.hasOwn(topics, query);
  const matches = defs.filter(d => names.includes(d.name) && d.id &&
    (!topic || seen.has(d.file) || d.name === 'SaveManager'));
  if (!matches.length) {
    console.error('Sin coincidencias. ' + help);
    process.exitCode = 1;
  }
  const refs = new Map(matches.map(d => [d.id, new Set()]));
  if (impact) for (const [file, {source, line}] of files) {
    function walk(n) {
      if (ts.isIdentifier(n)) {
        let id = checker.getSymbolAtLocation(n);
        if (id && (id.flags & ts.SymbolFlags.Alias)) id = checker.getAliasedSymbol(id);
        if (refs.has(id) && !matches.some(d => d.node === n))
          refs.get(id).add(file + ':' + line(n.getStart()));
      }
      ts.forEachChild(n, walk);
    }
    walk(source);
  }
  if (topic) console.log(['combat','flight','egg','world','persistence'].includes(query)
    ? 'docs/modules/' + query + '.md' : 'docs/ARCHITECTURE.md');
  for (const d of matches) {
    console.log(d.file + ':' + d.range + ' ' + d.name);
    if (impact) {
      const hits = [...refs.get(d.id)];
      console.log('  refs ' + hits.length + ' ' + hits.slice(0, 12).join(' ') + (hits.length > 12 ? ' …' : ''));
    }
  }
  if (!impact) for (const file of new Set(matches.map(d => d.file)))
    console.log(file + ' → ' + ([...files.get(file).deps].join(' ') || '—'));
}
