# 009 — Interface Resonance

Status: **aguardando aprovação**. Nada implementado.

## Objetivo

Aplicar a identidade e o layout Resonance v2 sem perder funcionalidades, sem gems novas e sem etapa de build.

Referências, por prioridade: SVGs, protótipo HTML, documento de implementação e, por último, as pranchas PNG. O pacote não entra no repositório (é público); entram só os SVGs da marca.

## O que o protótipo não cobre

| Ponto | Proposta |
|---|---|
| Não tem o campo de busca e endereço | Fica no topo do Início, com foco ao abrir; "Buscador" vai para Ajustes |
| Saudação "Bom dia, Danilo" | Saudação pela hora do aparelho; nome opcional em Ajustes. Sem nome: "Bom dia." |
| Atalhos sem edição | Acrescentar edição (o documento de implementação pede) |
| Sem estados de cota desligada ou Claude desconectado | O cartão do Claude mostra o que falta e como ligar |
| Login e autorização do conector | Mesma identidade |
| "Protótipo", "Exemplo", "Simulação", localStorage como banco | Não entram |

Das pranchas, ficam de fora: Ctrl K, avatar, abas "Atalhos" e "Cotas", tempo e barra de progresso do player, volume, "Iniciar com o sistema" e "Definir página inicial".

## Arquitetura

- Sinatra, ERB, CSS e JavaScript puros. Autenticação, CSRF, OAuth, MCP, cota, busca e SQLite sem mudança de contrato.
- As quatro áreas (Início, Narrar, Histórico, Ajustes) ficam **na mesma página**, trocadas por `#inicio`, `#narrar`, `#historico`, `#ajustes`. Assim a leitura não para ao navegar. Sem JavaScript, todas aparecem em sequência e os formulários continuam funcionando.
- Formulários voltam para a área de origem, com destino fixo no servidor (sem redirecionamento aberto).

## Impactos

- `views/`: index reescrita; login e authorize reestilizadas.
- `public/`: `style.css` reescrito; `player.js` ganha o player fixo; script novo de navegação; `logo.svg` (também favicon); Inter variável, subconjunto latino (49 KB, OFL, com a licença).
- `app.rb`: `POST /links/:id` (editar) e `POST /preferences` (nome e tema).
- `lib/store.rb`: atualizar atalho, apagando o ícone em cache se o endereço mudar. Sem mudança de esquema.
- Preferências: nome e tema no servidor (tabela `settings`); voz e velocidade continuam no navegador, porque dependem do aparelho.

## Critérios de aceite

Marca e visual
1. O logo é o SVG aprovado, com os mesmos paths, na barra lateral, no topo do celular, no login e no favicon.
2. Cores, raios, espaçamentos e medidas seguem o `:root` do protótipo, salvo os ajustes de contraste abaixo.
3. Nenhum recurso é carregado de terceiros (fonte e ícones locais).
4. Temas claro, escuro e sistema; o escolhido já vem na primeira pintura.

Navegação e layout
5. Acima de 720px: barra lateral de 224px e conteúdo de até 1120px. Até 720px: navegação inferior com quatro destinos, em coluna, com safe areas.
6. Sem rolagem horizontal em 320px e 375px, inclusive com nome de voz longo.

Início
7. Campo de busca com foco ao abrir, com o comportamento da spec 008.
8. Cartões do Claude e de narrar, atalhos e as duas narrações mais recentes. Sem formulário longo nem configuração.
9. Cota: percentual, renovação, hora da última leitura, "atualizando", erro e aviso de dado antigo (mais de 30 min). Falha nunca zera valores.

Narrar, player e histórico
10. "Ouvir agora" começa a falar no toque e salva sem recarregar a página. "Salvar no histórico" só salva.
11. O player continua ao trocar de área, com título, pausar, retomar e parar. Sem duração nem progresso.
12. Histórico com busca, texto expansível, ouvir e apagar com confirmação. "Vazio" e "nada encontrado" são mensagens diferentes.
13. Textos vindos do Claude aparecem ao voltar para a aba, sem interromper a leitura nem tocar sozinhos.
14. Sem voz disponível: mensagem com o que fazer; escrever e salvar continuam funcionando.
15. Velocidades 0,75×, 1×, 1,25×, 1,5× e 2×.

Ajustes e atalhos
16. Integrações (Claude, com conectar e desconectar), voz, aparência, atalhos, buscador, geral e sair.
17. Atalhos: adicionar, editar e remover; iniciais quando não há favicon.

Acessibilidade e leveza
18. Contraste WCAG AA: 4,5:1 em texto e 3:1 em controles.
19. Tudo usável por teclado, com foco visível, `aria-current` na navegação e avisos anunciados por leitor de tela.
20. Controles com pelo menos 44px; respeita `prefers-reduced-motion`; sem animação contínua; fundo opaco onde não houver `backdrop-filter`.
21. CSS, JavaScript e fonte somam menos de 120 KB.

## Divergências do protótipo, por acessibilidade

- Borda de campos e botões: 1,5:1 no escuro e 1,3:1 no claro. Passa a ter pelo menos 3:1.
- Laranja no tema claro: 4,4:1. Não é usado em texto, ou é escurecido.
- Rótulos da navegação inferior: de 10px para 12px.

## Plano de testes

RSpec (escritos antes, falhando):

- `interface_spec.rb`: logo idêntico ao aprovado; quatro áreas e navegação; busca no Início; tema e nome salvos, validados e escapados; estados da cota e do Claude; histórico vazio; nada externo; limite de peso; contraste calculado a partir das variáveis do CSS.
- `links_spec.rb`: editar atalho, recusa de endereço inválido, limpeza do ícone, CSRF e login exigidos.
- Os 94 testes atuais continuam sem alteração.

No navegador (conferência minha, fora do CI), com capturas no PR: 320, 375, 768 e 1280px, nos dois temas; teclado; leitura durante a troca de área; sem JavaScript; sem vozes.

Não dá para testar daqui: vozes reais, leitura em segundo plano e leitor de tela em aparelho. Fica para você conferir.

## Fora do escopo

Outros provedores, autoplay de textos recebidos, atualização em tempo real, reordenar atalhos e instalação como aplicativo (PWA).
