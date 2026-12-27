# 013 — Quatro wallpapers complementares

Status: **aguardando aprovação**. Nada implementado.

## Objetivo

Acrescentar Neon City, Sakura, Obsidian e Aquamarine ao final do manifesto. A coleção passa a 14.

## Análise

- O manifesto atual serve como está: entram quatro itens, sem mudar estrutura, IDs, ordem, padrão ou preferências.
- Cerca de 1,2 MB a mais no repositório. O carregamento continua sob demanda e sem serviço externo.
- Origem: imagens sintéticas geradas com OpenAI para o Arauto.

## Licença (decisão do mantenedor)

As quatro entram como `pending-project-owner-review`. `LICENSE.md` passa a separar as dez CC0 das quatro pendentes, e README e guia deixam de dizer que todas as paisagens são CC0. Como o repositório é público, publicar os arquivos os deixa visíveis sem permissão de reuso definida.

## Critérios de aceite

1. Dezesseis opções: 14 paisagens, Resonance e Sólido.
2. Escolhas gravadas não mudam.
3. Arquivos com o tamanho declarado; só a variante ativa é pedida no Início.
4. Licença de cada item correta no manifesto e em `LICENSE.md`.
5. Sem rolagem lateral em 320px; recorte conferido em celular.
6. Guia de aparência lista as 14.

## Testes

`spec/wallpaper_spec.rb` precisa mudar (pede aprovação): lista de 14 e licença conferida por grupo, em vez de todas CC0.
