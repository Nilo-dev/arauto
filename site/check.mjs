// Falha se o site montado tiver link interno, âncora ou imagem quebrados.
import fs from 'node:fs';
import path from 'node:path';

const dist = path.join(import.meta.dirname, 'dist');
const base = '/arauto/';
const walk = dir => fs.readdirSync(dir, { withFileTypes: true }).flatMap(entry =>
  entry.isDirectory() ? walk(path.join(dir, entry.name)) : [path.join(dir, entry.name)]);
const pages = walk(dist).filter(file => file.endsWith('.html'));
const ids = new Map(pages.map(file => [file, new Set([...fs.readFileSync(file, 'utf8').matchAll(/\sid="([^"]*)"/g)].map(m => m[1]))]));

const broken = [];
for (const page of pages) {
  const url = new URL(base + path.relative(dist, page).replace(/index\.html$/, ''), 'http://site');
  const html = fs.readFileSync(page, 'utf8').replace(/<script\b[\s\S]*?<\/script>/g, '');
  for (const [, raw] of html.matchAll(/\s(?:href|src)="([^"]*)"/g)) {
    if (/^(https?:|mailto:|data:)/.test(raw)) continue;
    const link = new URL(raw.replaceAll('&amp;', '&'), url);
    let target = path.join(dist, decodeURIComponent(link.pathname.slice(base.length)));
    if (fs.existsSync(target) && fs.statSync(target).isDirectory()) target = path.join(target, 'index.html');
    const anchor = decodeURIComponent(link.hash.slice(1));
    const ok = link.pathname.startsWith(base) && fs.existsSync(target) && (!anchor || ids.get(target)?.has(anchor));
    if (!ok) broken.push(`${path.relative(dist, page)} -> ${raw}`);
  }
}
if (broken.length) {
  console.error(`Links quebrados:\n${broken.join('\n')}`);
  process.exit(1);
}
console.log(`${pages.length} páginas, links conferidos.`);
