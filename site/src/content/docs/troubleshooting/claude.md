---
title: "Problemas com o Claude"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/troubleshooting/claude.md
---
## O Claude mostra erro 403 ao conectar

Quase sempre é um firewall ou proteção contra robôs barrando a Anthropic. Na primeira instalação do projeto, uma regra personalizada da Cloudflare bloqueava o `POST /mcp`.

Na Cloudflare, abra **Security → Events**, procure o bloqueio e veja qual serviço o fez.

### Regra personalizada (Custom rules)

Crie uma regra com a expressão abaixo, ação **Skip** (todas as regras personalizadas restantes) e coloque-a **em primeiro lugar**. Troque o domínio pelo seu.

```
(http.host eq "arauto.exemplo.com"
 and ip.src in {160.79.104.0/21 153.61.208.0/20}
 and (http.request.uri.path in {"/mcp" "/oauth/token" "/oauth/register"}
      or starts_with(http.request.uri.path, "/.well-known/oauth-")))
```

As faixas são a [saída da Anthropic](https://platform.claude.com/docs/api/ip-addresses) e são compartilhadas por todos os clientes dela. Confira a lista ao criar a regra. A exceção só pula o firewall: a senha e o OAuth continuam valendo.

### Bot Fight Mode (plano gratuito)

[Não aceita exceção por regra](https://developers.cloudflare.com/bots/get-started/bot-fight-mode/). Para liberar, é preciso desligá-lo, o que tira essa proteção do domínio inteiro.

### Nada nos eventos

Confira se o endereço cadastrado não termina em `/mcp/`, com barra.

## Não conecta, sem erro claro

Abra `https://SEU-ENDERECO/.well-known/oauth-authorization-server` no navegador. Deve aparecer um JSON.

- **Endereços começando com `http://` no JSON:** o proxy não está enviando `X-Forwarded-Proto`. Veja [proxy reverso](/arauto/administration/remote-access/#opção-2-proxy-reverso).
- **Erro 404:** o Arauto está sem senha ou desatualizado.
- **Não carrega:** o problema está no túnel, no proxy ou no DNS.
