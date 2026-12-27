import { readFileSync } from 'node:fs';
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

const sidebar = JSON.parse(readFileSync(new URL('./sidebar.json', import.meta.url), 'utf8'));

export default defineConfig({
  site: 'https://nilo-dev.github.io',
  base: '/arauto',
  integrations: [starlight({
    title: 'Arauto',
    description: 'Página inicial de navegador, open source e auto-hospedada.',
    logo: { src: './src/assets/gerado/logo.svg' },
    favicon: '/favicon.svg',
    locales: { root: { label: 'Português', lang: 'pt-BR' } },
    customCss: ['./theme.css'],
    social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/Nilo-dev/arauto' }],
    sidebar,
  })],
});
