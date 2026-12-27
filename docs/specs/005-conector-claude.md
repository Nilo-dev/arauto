# 005 — Conector do Claude

Issue: #7

## Objetivo
Dizer ao Claude "envie esse texto pro Arauto" e o texto aparecer no histórico, pronto para ouvir.

## Como
Servidor MCP em `/mcp`, adicionado no Claude como conector personalizado, com login OAuth usando a senha do próprio Arauto. Sem serviço de terceiros e sem dependência nova.

## Critérios de aceite
- O conector expõe a ferramenta `narrar` (texto e título opcional), que salva no histórico
- Conectar pede a senha do Arauto e uma confirmação mostrando quem vai receber o acesso
- Sem token válido, `/mcp` responde 401 apontando a descoberta OAuth
- Só o callback do Claude e endereços locais (Claude Code) podem receber autorização
- PKCE obrigatório, código de uso único, token de acesso de 1 hora e renovação rotativa
- O banco guarda só o hash dos tokens
- Trocar a senha ou clicar em "Desconectar o Claude" revoga o acesso
- Sem senha configurada, o conector fica desligado
- README explica como conectar

## Fora do escopo
Cota do Claude (issue própria).
