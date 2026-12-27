# 011 — Coleção de dez wallpapers

Status: **aguardando aprovação**. Nada implementado.

## Objetivo

Acrescentar Glacier, Ice Lake, Aurora, Silver Flow, Meadow e Tropical ao seletor da spec 010, sem mudar o comportamento.

## Análise

- Os quatro anteriores no pacote são idênticos aos do repositório (arquivos e manifesto, exceto o campo de licença). Identificadores e preferências não mudam.
- O padrão continua Ember Dunes. Resonance e Sólido continuam.
- O código já lê o manifesto: entram arquivos e manifesto, sem rota nova.
- O repositório cresce cerca de 1,25 MB. A página inicial continua baixando só a imagem ativa; as miniaturas só em Ajustes.
- O cálculo de contraste da spec 010 já usa o pior caso (branco e preto puros atrás do vidro), então cobre as imagens claras.
- Neon City e Sakura aparecem na prancha, mas não estão no pacote; ficam de fora.

## Licença

O pacote marca as imagens como pendentes. A decisão CC0 valeu para as quatro primeiras; **as seis novas só entram com confirmação do mantenedor**. `LICENSE.md` passa a citar as dez.

## Critérios de aceite

1. Doze opções: dez paisagens, Resonance e Sólido, com nome e miniatura.
2. Quem tinha uma escolha gravada continua com ela e com os mesmos ajustes.
3. Cada paisagem tem os três arquivos com o tamanho declarado no manifesto.
4. Só a variante ativa é pedida no Início.
5. Com os padrões, texto legível nas seis novas, nos dois temas.
6. Sem rolagem lateral em 320px com as doze opções.
7. README e guia de aparência sem a contagem antiga.

## Plano de testes

`spec/wallpaper_spec.rb` **precisa mudar** (pede aprovação): a lista passa de 4 para 10 nos testes de manifesto e de opções. Acrescentar: preferência antiga preservada.

No navegador: as seis novas nos dois temas, em 375 e 1280px, com capturas no PR.
