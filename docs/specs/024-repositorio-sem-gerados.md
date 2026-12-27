# 024 — Repositório sem arquivos gerados

## Problema

Arquivos de `site/` gerados pela instalação e pelo build (`node_modules`, `dist`, `.astro` e o conteúdo copiado de `docs/`) foram versionados por engano.

## Critérios de aceite

1. Nenhum arquivo versionado está na lista do `.gitignore`.
2. Os arquivos-fonte do site continuam, e o build passa numa cópia limpa.

O histórico não é reescrito: os arquivos antigos continuam nele.
