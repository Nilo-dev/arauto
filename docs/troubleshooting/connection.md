# Problemas de conexão

## ERR_CONNECTION_REFUSED na rede local

`ARAUTO_BIND` está em `127.0.0.1`. Troque para `0.0.0.0` no `.env` e rode `docker compose up -d`.

## Bad Gateway

O túnel ou proxy não alcança o Arauto. Confira com `docker compose ps` e `docker compose logs`, e veja a tabela do [Cloudflare Tunnel](../administration/remote-access.md#opção-1-cloudflare-tunnel).

## Aparece "Sem conexão com o Arauto. Nada foi salvo."

O navegador não conseguiu falar com o servidor. Confira a rede e se o contêiner está no ar (`docker compose ps`), depois use **Tentar de novo** no próprio aviso. O que você digitou continua na tela.
