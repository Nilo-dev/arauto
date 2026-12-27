# 016 — Site da documentação

Status: **aguardando aprovação**. Nada implementado.

## Objetivo

Publicar `docs/` como site com busca e navegação lateral, em Astro Starlight no GitHub Pages, em `https://nilo-dev.github.io/arauto/`.

## Protótipo (27/12/2026, fora do repositório)

Astro 7.5.3, Starlight 0.43.4, Node 22.

- Ler `docs/` direto **falha**: o Starlight exige `title` no cabeçalho de cada página.
- Um script que gera a cópia na hora da montagem (título tirado do primeiro `#`, links `.md` reescritos) produziu 19 páginas com busca; links e âncoras conferidos, só faltou o ícone da aba.

## Proposta

- `site/`: projeto Node com versões fixadas em `package-lock.json`.
- `site/prepare.mjs` gera `site/src/content/docs/`, que **não é versionado**. A fonte continua só em `docs/`, sem cabeçalho extra, e legível no GitHub. `docs/specs/` fica de fora.
- Links para fora de `docs/` (LICENSE, CONTRIBUTING) apontam para o GitHub.
- Página inicial com logo, chamada e captura, com vidro; artigos em superfície sólida.
- Cores Ember, Violet e Obsidian, fonte Inter e logo aprovada; tema claro e escuro.
- `.github/workflows/site.yml`: monta em PR e publica só a partir da `main`, com permissões mínimas (`pages: write`, `id-token: write` apenas no job de publicação).
- `.dockerignore` passa a excluir `site/`: nada entra no contêiner do Arauto.
- Sem analytics, fontes ou scripts externos.
- O README ganha o link do site; os links de ajuda da aplicação continuam no GitHub.

## Do mantenedor

Ligar em **Settings → Pages → Source: GitHub Actions**, antes do merge.

## Critérios de aceite

1. Todas as páginas de usuário de `docs/` aparecem no menu, na ordem de `docs/README.md`.
2. Nenhum conteúdo versionado em duplicidade.
3. Nenhum link interno, âncora ou imagem quebrado; a montagem falha se houver.
4. Busca funciona; sem rolagem lateral em 320px; navegação por teclado; contraste AA.
5. O contêiner do Arauto e suas dependências não mudam.

## Testes

- RSpec: `.dockerignore`, gatilhos e permissões do workflow, saída gerada no `.gitignore`.
- No CI: montar o site e conferir os links do resultado.
- No navegador: busca, 320px, teclado, contraste e capturas.
