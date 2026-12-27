# 019 — Componentes

Status: **aguardando aprovação**. Nada implementado. Depende de 018.

## Auditoria

- Quatro selects nativos: tema, buscador, voz e velocidade.
- Efeitos de vidro é checkbox; sliders já mostram o valor; confirmações usam `confirm()` do navegador; dicas usam `title`.

## Proposta

- **Selects:** continuam `<select>`, com `appearance: base-select` como aprimoramento. Chrome e Edge 135+ e Safari 27 ganham o visual Resonance; teclado, leitor de tela e posicionamento ficam com o navegador. Firefox mantém o nativo estilizado. Em tela de toque fica o seletor do sistema. Sem componente próprio em JavaScript.
- **Tema:** controle segmentado com rádios e ícones.
- **Vidro:** checkbox com aparência de switch e `role="switch"`.
- **Confirmações:** `<dialog>` com fade e escala; Esc cancela; foco volta ao botão.
- **Accordions, vazios, avisos e erros:** um estilo comum. Incluir o vazio de atalhos e revisar o aviso de falta de vozes, com link para o artigo.
- **Tooltips:** só nos botões de ícone, visíveis também por foco.
- Menu contextual e reordenação de atalhos ficam fora (refinamentos futuros).

## Critérios de aceite

1. Tudo operável por teclado, com foco visível.
2. Nenhum controle perde nome ou função para leitor de tela.
3. Sem JavaScript, os formulários continuam enviando os mesmos campos.
4. Lista aberta não sai da tela em 320px.
5. Contraste AA nos dois temas, com vidro ligado e desligado.

## Testes

RSpec para a marcação; navegador para teclado, `dialog` e 320px. Leitor de tela: conferência manual sua, não automatizável.

## Documentação

Capturas e `docs/guides/appearance.md`.
