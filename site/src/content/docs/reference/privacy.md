---
title: "Privacidade e segurança"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/reference/privacy.md
---
## Onde ficam os dados

Atalhos, histórico, preferências e autorizações ficam em um arquivo SQLite no seu servidor (no Docker Compose, no volume `dados`).

## O que sai do servidor ou do aparelho

- **Ícones dos atalhos:** o servidor visita o site de cada atalho para buscar o ícone, sem serviço de terceiros.
- **Busca:** o termo vai para o buscador escolhido.
- **Vozes:** algumas vozes do navegador ou do sistema enviam o texto a um serviço do fabricante.
- **Claude:** os textos que ele envia passam pela sua conversa com o Claude.
- **Cota:** o Claude Code do servidor consulta a sua conta. O Arauto não vê o token.

## Acesso

- A sessão do navegador dura 30 dias. **Sair** encerra só aquele navegador.
- Trocar a senha encerra todas as sessões e desconecta o Claude.
- Depois de 10 senhas erradas em um minuto, o login pausa para todos.
- O conector só permite enviar textos.
