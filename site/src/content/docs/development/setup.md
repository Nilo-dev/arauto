---
title: "Preparar o ambiente de desenvolvimento"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/development/setup.md
---
## Antes de começar

Ruby, Bundler e as bibliotecas de desenvolvimento do SQLite. O contêiner usa Ruby 3.3.

## Passos

```sh
bundle install
bundle exec rspec
bundle exec rackup
```

## Resultado esperado

Os testes passam e a página responde em `http://localhost:9292`.

## Próximo passo

[Como contribuir](https://github.com/Nilo-dev/arauto/blob/main/CONTRIBUTING.md).

## Site da documentação

O site é gerado a partir de `docs/`; edite só os arquivos de lá. Com Node 22.12 ou mais novo:

```bash
cd site
npm ci
npm run build    # monta e confere os links
npm run preview  # http://localhost:4321/arauto/
```

A publicação no GitHub Pages acontece quando a mudança chega à `main`.
