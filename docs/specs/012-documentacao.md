# 012 — Documentação

Status: **aguardando aprovação**. Nada implementado. Depende da 011 (capturas e guia de aparência).

## Objetivo

README como apresentação; documentação separada por tarefa (Diátaxis), do simples ao detalhado.

## Estrutura e inventário

| Seção atual do README | Destino |
|---|---|
| Apresentação, O que já faz | `README.md` |
| Instalação | `docs/getting-started/installation.md` |
| (novo) primeiro atalho e primeira narração | `docs/getting-started/first-steps.md` (tutorial) |
| Acesso pela internet (HTTPS) | `docs/administration/remote-access.md` |
| Plano de fundo | `docs/guides/appearance.md` |
| Usar como página inicial, busca | `docs/guides/browser-homepage.md` |
| Vozes | `docs/guides/voices.md` |
| Conectar o Claude | `docs/integrations/claude/connector.md` |
| Claude Code (não testado) | `docs/integrations/claude/claude-code.md` |
| Cota do Claude | `docs/integrations/claude/usage-limits.md` |
| Atualização | `docs/administration/updates.md` |
| Solução de problemas | `docs/troubleshooting/` (índice por sintoma: conexão, login, Claude, narração) |
| Desenvolvimento | `docs/development/setup.md` |
| (novo) variáveis | `docs/reference/environment.md` |
| (novo) privacidade e segurança | `docs/reference/privacy.md` |
| (novo) regras editoriais | `CONTRIBUTING.md` |

`docs/specs/` fica onde está. `docs/README.md` é o índice.

## Padrões

Uma tarefa por página; título com a ação; pré-requisitos, passos numerados, resultado esperado, se der errado, próximo passo. Aviso de segurança ao lado da ação. Cada comando em um só lugar; o resto aponta para ele. Português.

`CLAUDE.md` e `CONTRIBUTING.md` passam a exigir: funcionalidade só está pronta com a documentação atualizada.

## Correções de conteúdo, conferidas no código e nas fontes

1. **Faixas da Anthropic estão incompletas.** O README cita só `160.79.104.0/21`. A [lista oficial](https://platform.claude.com/docs/api/ip-addresses) inclui também `153.61.208.0/20`.
2. **Exceção de firewall ampla demais.** Passa a valer só para o host, essas faixas e os caminhos de máquina (`/mcp`, `/oauth/token`, `/oauth/register`, `/.well-known/oauth-*`). Avisar que as faixas são de todos os clientes da Anthropic.
3. **Bot Fight Mode** não aceita exceção por regra ([Cloudflare](https://developers.cloudflare.com/bots/get-started/bot-fight-mode/)): mantido.
4. **Bloqueio de login é global:** 10 erros em um minuto, de qualquer pessoa, pausam o login também do dono. Documentar.
5. **Sem senha, a página fica aberta** (fora do Docker Compose, que exige senha).
6. **Atualização automática não espera o CI** e executa o que estiver na `main`.
7. **Sair** encerra só aquele navegador; trocar a senha encerra todas as sessões e desconecta o Claude.

## Capturas e links na aplicação

- Capturas reais da aplicação em execução, com dados de demonstração, sem endereço, nome ou token reais. Logo: o SVG aprovado.
- Links de ajuda contextuais: cota, vozes, HTTPS, conector, página inicial (os atuais, que apontam para âncoras do README) e um novo no plano de fundo.

## Critérios de aceite

1. Todo procedimento atual existe no destino da tabela.
2. README cabe em poucas telas: logo, captura, funcionalidades, início rápido, links e licença.
3. Links relativos, âncoras e imagens válidos; links da aplicação apontam para arquivos que existem.
4. Comandos, variáveis, portas e prazos conferem com o código.
5. Capturas com texto alternativo e sem dados pessoais.
6. Nenhuma mudança de comportamento; só os endereços de ajuda e um link novo.

## Plano de testes

- `spec/docs_spec.rb` (novo): arquivos da tabela; links e âncoras; imagens com texto alternativo; links da aplicação; variáveis do `.env.example` e do `compose.yaml` documentadas; README com até 80 linhas; regra de firewall com as duas faixas.
- **Testes atuais que precisam mudar** (pede aprovação): `guide_spec`, `voices_spec`, `usage_spec` e `search_spec` procuram texto e seções no README. Passam a procurar nas páginas novas, com as mesmas exigências.
- Conferência manual de capturas e leitura no celular pelo GitHub.

## Site (Astro Starlight + GitHub Pages)

Vale a pena pela busca e navegação lateral, **como etapa 3, em PR próprio**, depois da reorganização:

- pasta `site/` com Node só no CI; nada no contêiner do Arauto;
- fonte única em `docs/`; antes de adotar, um teste precisa provar que o Starlight lê Markdown de fora de `src/content/docs` e converte os links relativos;
- o mantenedor precisa ligar o GitHub Pages (Settings → Pages → GitHub Actions).
