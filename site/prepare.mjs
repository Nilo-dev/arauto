// Gera o conteúdo do site a partir de ../docs. Nada do que sai daqui é versionado.
import fs from 'node:fs';
import path from 'node:path';

process.chdir(import.meta.dirname);
const docs = path.resolve('../docs');
const out = path.resolve('src/content/docs');
const base = '/arauto';
const github = 'https://github.com/Nilo-dev/arauto/blob/main/';
const ignored = ['specs', 'assets'];

const walk = dir => fs.readdirSync(dir, { withFileTypes: true }).flatMap(entry => {
  const full = path.join(dir, entry.name);
  if (entry.isDirectory()) return ignored.includes(entry.name) ? [] : walk(full);
  return entry.name.endsWith('.md') ? [full] : [];
});
const slug = rel => rel.replace(/\.md$/, '').replace(/(^|\/)README$/, '$1').replace(/\/$/, '');

// Links entre páginas viram rotas do site; o que fica fora de docs/ aponta para o GitHub.
const rewrite = (text, file) => text.replace(/\]\((?!https?:|mailto:|#)([^)#\s]+)(#[^)\s]*)?\)/g, (_, to, hash = '') => {
  const target = path.relative(docs, path.resolve(path.dirname(file), to));
  const outside = target.startsWith('..') || !target.endsWith('.md') || ignored.includes(target.split('/')[0]);
  if (outside) return `](${github}${path.posix.join('docs', target)}${hash})`;
  if (target === 'README.md') return `](${base}/${hash})`;
  const route = slug(target);
  return `](${base}/${route}/${hash})`;
});

for (const dir of [out, 'src/assets/gerado', 'public']) {
  fs.rmSync(dir, { recursive: true, force: true });
  fs.mkdirSync(dir, { recursive: true });
}

const titles = new Map();
for (const file of walk(docs)) {
  const rel = path.relative(docs, file);
  if (rel === 'README.md') continue; // é o índice: vira o menu
  const text = fs.readFileSync(file, 'utf8');
  const heading = text.match(/^# (.+)$/m);
  if (!heading) throw new Error(`docs/${rel} não tem título (# ...)`);
  titles.set(slug(rel), heading[1]);
  const dest = path.join(out, rel.replace(/README\.md$/, 'index.md'));
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  const body = rewrite(text.replace(heading[0], '').trimStart(), file);
  fs.writeFileSync(dest, `---\ntitle: ${JSON.stringify(heading[1])}\neditUrl: ${github.replace('/blob/', '/edit/')}docs/${rel}\n---\n${body}`);
}

// Menu na ordem de docs/README.md. Páginas não listadas entram no grupo da própria pasta.
const groups = [];
const listed = new Set();
for (const line of fs.readFileSync(path.join(docs, 'README.md'), 'utf8').split('\n')) {
  const group = line.match(/^## (.+)$/);
  if (group) { groups.push({ label: group[1], items: [] }); continue; }
  const link = line.match(/^- \[(.+)\]\(([^)#]+)\)/);
  if (!link) continue;
  const [, label, to] = link;
  if (to.startsWith('..')) {
    groups.at(-1).items.push({ label, link: github + path.posix.join('docs', to) });
  } else {
    listed.add(slug(to));
    groups.at(-1).items.push({ label, slug: slug(to) });
  }
}
for (const [route, label] of titles) {
  if (listed.has(route)) continue;
  const folder = route.split('/')[0];
  const group = groups.find(g => g.items.some(i => i.slug === folder || i.slug?.startsWith(folder + '/')));
  if (!group) throw new Error(`docs/${route}.md não está em docs/README.md`);
  group.items.push({ label, slug: route });
}
fs.writeFileSync('sidebar.json', JSON.stringify(groups, null, 2));

fs.copyFileSync('landing.mdx', path.join(out, 'index.mdx'));
fs.copyFileSync(path.join(docs, 'assets/inicio.jpg'), 'src/assets/gerado/inicio.jpg');
fs.copyFileSync('../public/logo.svg', 'src/assets/gerado/logo.svg');
fs.copyFileSync('../public/logo.svg', 'public/favicon.svg');
fs.copyFileSync('../public/inter.woff2', 'src/assets/gerado/inter.woff2');
fs.copyFileSync('../public/inter-LICENSE.txt', 'public/inter-LICENSE.txt');
