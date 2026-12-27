# 018 — Movimento

Status: **aguardando aprovação**. Nada implementado. Depende de 017 (testes de navegador).

## Auditoria

- Já existe: `--fast` (150 ms), `--slow` (220 ms), transições de cor e movimento reduzido.
- Falta: tokens de curva, feedback de pressionar além do brilho, transição entre áreas, accordions e barras.
- **Muda uma decisão da spec 015** ("sem mover nada"): passa a haver compressão e elevação discretas.
- As quatro áreas são um só documento, então a troca não recarrega e a narração continua.

## Proposta

- Tokens `--motion-*` e `--ease-*` do documento de referência, no lugar de `--fast` e `--slow`.
- Botões: escala 0,98 ao pressionar. Atalhos: sobem 2px no hover (só com mouse).
- Troca de área com View Transitions no mesmo documento; fundo e navegação ficam parados. Sem suporte, troca direta.
- `details` abre e fecha suavemente onde o navegador suportar; fora dele, como hoje.
- Barras de cota animam até o novo valor (efeito visível com a 020).
- Unir as duas regras de `prefers-reduced-motion` em uma.
- Só `transform` e `opacity` (a altura do accordion é a exceção).

## Critérios de aceite

1. Nada não clicável reage ao toque.
2. Trocar de área não bloqueia cliques nem move fundo e menu.
3. Foco vai para o título como hoje.
4. Movimento reduzido: nenhuma escala, deslocamento ou transição.
5. Narração não é interrompida ao trocar de área.
6. CLS abaixo de 0,1; carregamento sem regressão medida antes e depois.

## Testes

Navegador: estilos calculados com e sem movimento reduzido, foco após navegar e ausência de View Transitions.

## Documentação

Nenhuma.
