---
title: "Conectar o claude.ai ao Arauto"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/integrations/claude/connector.md
---
Com o conector, você pede "envie esse texto pro Arauto" e ele aparece no histórico. O Claude só consegue **enviar** textos: ele não lê seus atalhos nem o histórico.

## Antes de começar

- O Arauto precisa ter senha (`ARAUTO_PASSWORD`).
- É preciso um endereço público com [HTTPS](/arauto/administration/remote-access/), porque a conexão parte dos servidores da Anthropic, não do seu aparelho.
- No plano gratuito do Claude, só é possível ter um conector personalizado.

## Passos

A página do Arauto mostra o seu endereço em **Ajustes → Integrações → Como conectar**.

1. No [claude.ai](https://claude.ai/customize/connectors) ou no app de computador, abra **Personalizar → Conectores** e escolha **Adicionar conector personalizado**.
2. Nome: `Arauto`. Endereço: o seu, com `/mcp` e sem barra no final, por exemplo `https://arauto.exemplo.com/mcp`.
3. A tela deve detectar OAuth. Se perguntar como entrar, escolha o login com OAuth, e não a opção sem login.
4. Em **OAuth client**, escolha **Registro automático (DCR)**. A opção de identidade publicada pelo Claude não funciona com o Arauto.
5. Toque em **Adicionar** e, se aparecer, em **Conectar**.
6. Na página do Arauto que abrir, digite a senha (se você ainda não estiver logado) e toque em **Autorizar**.

## Testar

1. Abra uma conversa.
2. Confira em **+ → Conectores** se o Arauto está ligado e peça: "envie um texto de teste pro Arauto".
3. Recarregue a página do Arauto. O texto estará no histórico.

O conector fica na sua conta, então depois também vale no app do celular. O Claude pode pedir permissão para usar a ferramenta; você decide se libera sempre.

## Desconectar

Use **Desconectar o Claude** em **Ajustes → Integrações** ou troque a senha. Depois de 90 dias sem uso, é preciso conectar de novo.

## Se der errado

Veja [problemas com o Claude](/arauto/troubleshooting/claude/).
