# 023 — Fundo estável na rolagem

## Problema

No celular, a barra de endereço aparece ou some ao rolar. A altura da tela muda e o fundo, preso às quatro bordas, é redimensionado junto: a imagem "pula".

## Critérios de aceite

1. A camada do fundo tem a maior altura que a tela pode ter (`100lvh`), e não muda quando a barra aparece ou some.
2. Sem suporte a `lvh`, usa `100vh`.
3. A camada continua sem criar rolagem.
