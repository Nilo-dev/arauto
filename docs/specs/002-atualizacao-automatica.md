# 002 — Atualização automática

## Problema
Depois de um merge, quem hospeda precisa entrar no servidor para atualizar.

## Comportamento esperado
Opcional, para quem instalou com `git clone` e `docker compose`, em Linux com systemd.

1. `sudo ./scripts/install-auto-update.sh` instala um timer que roda a cada 2 minutos, com o usuário que chamou o `sudo`.
2. Com commit novo em `origin/main`, o servidor avança a cópia local e recria o contêiner.
3. Sem commit novo, não reconstrói nada.
4. Se a construção falhar, a tentativa se repete na próxima execução.
5. Se a cópia local divergiu ou está em outra branch, nada é alterado e o erro aparece no log.
6. O servidor não precisa de credencial (repositório público) nem aceita conexões para isso.

A página também deve aceitar login atrás de um proxy ou túnel HTTPS.

## Segurança
Quem consegue escrever na `main` consegue executar código no servidor. Ative só se confiar em quem faz os merges.

## Fora do escopo
Voltar sozinho para a versão anterior quando o contêiner novo falha ao iniciar.
