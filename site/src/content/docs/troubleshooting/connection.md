---
title: "Problemas de conexão"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/troubleshooting/connection.md
---
## ERR_CONNECTION_REFUSED na rede local

`ARAUTO_BIND` está em `127.0.0.1`. Troque para `0.0.0.0` no `.env` e rode `docker compose up -d`.

## Bad Gateway

O túnel ou proxy não alcança o Arauto. Confira com `docker compose ps` e `docker compose logs`, e veja a tabela do [Cloudflare Tunnel](/arauto/administration/remote-access/#opção-1-cloudflare-tunnel).
