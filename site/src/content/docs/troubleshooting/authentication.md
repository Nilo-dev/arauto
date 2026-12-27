---
title: "Problemas de login"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/troubleshooting/authentication.md
---
## Muitas tentativas

Depois de 10 senhas erradas em um minuto, o login pausa. Espere um minuto.

A contagem vale para todos juntos: erros de outra pessoa também pausam o seu login. Sessões já abertas continuam funcionando.

## Esqueci a senha

Ela está no `.env`. Se mudar, rode `docker compose up -d`; isso encerra as sessões abertas e desconecta o Claude.

## O navegador pede usuário

O Arauto pede só a senha.
