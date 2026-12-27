---
title: "Acessar pela internet com HTTPS"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/administration/remote-access.md
---
Necessário para usar fora de casa e para conectar o claude.ai. Coloque um túnel ou um proxy na frente do Arauto. Com túnel, não é preciso abrir porta no roteador.

> **Segurança:** a página fica acessível a qualquer pessoa na internet, protegida pela sua senha. Use uma senha longa e única.

## Antes de começar

O Arauto [instalado](/arauto/getting-started/installation/), com senha, e um domínio.

## Opção 1: Cloudflare Tunnel

1. Com um domínio na Cloudflare, crie um túnel e adicione um nome público (por exemplo `arauto.exemplo.com`).
2. Escolha o serviço de destino conforme o lugar onde o `cloudflared` roda:

   | `cloudflared` | `ARAUTO_BIND` no `.env` | Serviço no túnel |
   | --- | --- | --- |
   | Instalado direto no servidor | `127.0.0.1` | `http://127.0.0.1:9292` |
   | Em um contêiner Docker ou em outra máquina | `0.0.0.0` | `http://IP-DO-SERVIDOR:9292` |

Dentro de um contêiner, `127.0.0.1` é o próprio contêiner, e o resultado é **Bad Gateway**.

Com `0.0.0.0`, outros aparelhos da sua rede também alcançam a porta, sem HTTPS.

## Opção 2: proxy reverso

O proxy precisa repassar o nome do site e avisar que a conexão é HTTPS. O Caddy já faz isso:

```
arauto.exemplo.com {
  reverse_proxy 127.0.0.1:9292
}
```

No nginx, dentro do seu `server` com HTTPS:

```nginx
location / {
  proxy_pass http://127.0.0.1:9292;
  proxy_set_header Host $host;
  proxy_set_header X-Forwarded-Proto $scheme;
}
```

## Resultado esperado

`https://arauto.exemplo.com` abre a tela de senha.

## Se der errado

Veja [problemas de conexão](/arauto/troubleshooting/connection/).

## Próximo passo

[Conectar o Claude](/arauto/integrations/claude/connector/).
