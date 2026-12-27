# 015 — Polimento visual e de usabilidade

Status: **aguardando aprovação**. Nada implementado. Depois da 014.

## Já existe e é mantido

- `--green` (`#46D99A` no escuro, variante no claro), usado em "Conectado" com círculo e texto.
- Enter submete a busca; `prefers-reduced-motion` desliga transições; ícones da navegação em SVG com 20px.
- Favicon de 32px, iniciais como reserva, "Adicionar" na mesma grade.
- Vidro, desligamento do vidro, `prefers-reduced-transparency` e placeholder com cor própria (014).

## O que muda

| Área | Mudança | Arquivos |
|---|---|---|
| Tokens | espaçamentos, raios, altura de controle (44px), tamanhos de ícone, durações (150ms e 220ms) como variáveis | `style.css` |
| Busca | uma só superfície de vidro; lupa à esquerda, botão `arrow-right` dentro, `aria-label="Pesquisar"`; hover, foco e pressionado | `index.erb`, `style.css` |
| Estados | componente único (`_status.erb`): conectado, desconectado, carregando, erro; ícone e texto, não só cor; recebe o nome do provedor | `views`, `style.css` |
| Rolagem | `scrollbar-width`/`scrollbar-color`, WebKit como reserva; trilho transparente; só com ponteiro fino; padrão do sistema em alto contraste | `style.css` |
| Ícones | Lucide copiado como SVG no sprite (sem dependência; licença ISC em `public/lucide-LICENSE.txt`) no lugar de ▶, ○, ●, ✓ e +; 16–18px em botões | `index.erb`, `style.css`, `player.js` se preciso |
| Espaço | valores da tabela do pedido; sob `max-height: 820px`, cartões mais compactos | `style.css` |
| Atalhos | nome em até 2 linhas, nome completo em `title`; hover e foco | `index.erb`, `style.css` |
| Transições | hover/foco 150ms; superfícies 220ms; wallpaper com esmaecimento de 250ms na troca; sem animação ao carregar | `style.css`, `app.js` |

Sem mudança em rotas, dados ou integrações.

## Limite medido

Hoje, com a cota ativa, **Recentes** começa a 901px do topo. A área útil de uma tela 1366×768 é de cerca de 650px: só ajustar espaços não basta. Critério proposto:

- área útil de 950px (1920×1080): parte de Recentes visível sem rolar;
- área útil de 650px (1366×768): Atalhos começa visível; Recentes fica abaixo.

Mostrar Recentes em 650px exigiria mudar a organização da página, fora deste pedido.

## Critérios de aceite

1. Busca é uma peça só; botão com nome acessível e 44px; Enter continua funcionando.
2. Nenhum caractere Unicode usado como ícone.
3. Os quatro estados se distinguem sem cor.
4. Rolagem de 8px, visível e utilizável no computador; nativa no celular.
5. Controles com 44px; sem rolagem lateral em 320, 375, 390 e 430px.
6. Espaço vertical conforme o limite acima; composição sem esticar em 2560×1440.
7. Contraste AA mantido (14 imagens, sólido, Resonance, dois temas, vidro ligado e desligado; padrões).
8. Tudo alcançável por teclado, com foco visível.

## Testes

- RSpec: nome do botão, sprite e ausência dos caracteres, componente de estado, tokens, regras de rolagem, `title` dos atalhos, licença.
- Testes atuais que citem a marcação trocada serão ajustados só no seletor, listados no PR.
- Navegador: medidas de posição e contraste, teclado, movimento reduzido, capturas antes e depois.
- Sem teste em aparelho real, Firefox ou Safari, salvo se estiverem disponíveis.
