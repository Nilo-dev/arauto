# 007 — Cota do Claude na página

Issue: #11

## Objetivo
Ver na página inicial quanto da cota da assinatura já foi usado.

## Como
Um script no servidor roda `claude -p /usage --output-format json` (Claude Code oficial, login do próprio usuário, sem chamar o modelo) e grava a resposta em `shared/`, que o contêiner também enxerga. O Arauto não lê nem guarda o token.

## Critérios de aceite
- Sem o recurso instalado, a seção não aparece
- Mostra uma barra para a sessão e para cada limite semanal, com percentual, renovação e hora da leitura
- "Atualizar" pede uma leitura nova, espera por ela e avisa se o servidor não responder
- Se o comando falhar ou o formato mudar, o último valor continua na página, com um aviso
- O instalador cria um timer de 10 minutos e um observador do botão, rodando como o usuário
- Recurso opcional e documentado no README, com o login por SSH

## Fora do escopo
Histórico de uso e alertas.
