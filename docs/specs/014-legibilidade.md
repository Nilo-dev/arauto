# 014 — Legibilidade sobre o wallpaper

Status: **aguardando aprovação**. Nada implementado. Depois da 013.

## Problema

Os textos soltos usam um fundo próprio com sombra grande (`--plate`), que aparece como mancha.

## Proposta

- Remover `--plate`.
- Scrim no topo, só em CSS, sobre `.wallpaper`: preto 42% no tema escuro, branco 65% no claro, até zero.
- Sombra de texto pequena apenas em texto direto sobre a imagem, com os valores de referência do pedido. Nada dentro de vidro.
- No tema claro, a saudação volta a usar texto escuro (hoje é sempre claro).
- O controle **Escurecimento** continua como camada uniforme. O scrim é fixo: **sem controle novo**.
- **Atalhos** e **Recentes** passam a ficar em um painel de vidro.

## Por que o painel

Um scrim que chega a zero não protege o meio da página. Medição aproximada nas 14 imagens, na área dos atalhos, com 25% de escurecimento e sem scrim (mínimo AA para texto normal: 4,5):

| Tema | Resultado |
|---|---|
| Claro (texto escuro) | abaixo de 4,5 em 13 de 14 no computador |
| Escuro (texto claro) | abaixo de 4,5 em Glacier, Ice Lake, Meadow, Tropical, Sakura e Aquamarine no computador |

Alternativa descartada: scrim que não chega a zero. Lavaria a imagem inteira, contra o pedido de preservar o wallpaper nas áreas livres.

## Critérios de aceite

1. Nenhum texto com fundo ou sombra própria em forma de mancha.
2. Contraste de 4,5:1 (normal) e 3:1 (grande) nas 14 imagens, dois temas, computador e celular: saudação, subtítulo, títulos, nomes dos atalhos, placeholders, texto secundário e indicadores de estado.
3. A sombra de texto não conta para o cálculo de contraste.
4. Com os padrões; escurecimento ou opacidade reduzidos pelo usuário podem ficar abaixo, e o guia avisa.
5. Sem processamento de imagem em JavaScript; vidro atual preservado.
6. Captura do README refeita.

Se uma imagem não passar com 42%/65%, o valor do scrim é ajustado e informado no PR.

## Testes

- RSpec: sem `--plate`; scrim por tema; sombra só nos textos soltos; painel nas duas seções.
- Teste atual que muda (pede aprovação): "protege o texto solto sobre a imagem" em `wallpaper_spec.rb`.
- Navegador: medir o contraste com os pixels reais atrás de cada texto, nas 14 imagens.
