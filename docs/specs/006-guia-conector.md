# 006 — Conexão do Claude mais simples

Issue: #9

## Objetivo
Quem instala o Arauto conecta o Claude sem precisar adivinhar nada.

## Critérios de aceite
- Sem o Claude conectado, a página mostra o endereço do conector (`/mcp`) e os passos
- Se a página não foi aberta por HTTPS, ela avisa que o claude.ai não vai conseguir conectar
- Atrás de um proxy que informa HTTPS, o endereço mostrado usa `https`
- Sem senha configurada, nada disso aparece
- O README cobre o passo a passo (claude.ai e Claude Code), HTTPS por túnel ou proxy e a solução dos problemas conhecidos

## Fora do escopo
Cota do Claude (issue própria).
