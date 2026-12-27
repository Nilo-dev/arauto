# Variáveis de ambiente

No Docker Compose, vão no arquivo `.env`. Depois de mudar, rode `docker compose up -d`.

| Variável | Padrão | Para quê |
| --- | --- | --- |
| `ARAUTO_PASSWORD` | sem padrão | Senha da página. O Docker Compose não sobe sem ela. O `.env.example` traz um valor que deve ser trocado. |
| `ARAUTO_SECRET` | vazio | Chave das sessões. Vazia, é gerada e guardada junto dos dados. |
| `ARAUTO_PORT` | `9292` | Porta publicada pelo Docker Compose. |
| `ARAUTO_BIND` | `127.0.0.1` | Endereço em que o Docker Compose publica a porta. `0.0.0.0` libera a rede. |

Só fora do Docker Compose:

| Variável | Padrão | Para quê |
| --- | --- | --- |
| `ARAUTO_DB` | `data/arauto.db` | Arquivo do banco. |
| `ARAUTO_SHARED` | `shared/` | Pasta de troca com a leitura da cota. |

> **Segurança:** sem `ARAUTO_PASSWORD`, fora do Docker Compose, a página fica aberta a quem alcançá-la, e o conector do Claude fica desligado.

`ARAUTO_VERSION` é preenchida pela atualização automática com o commit em execução e aparece em **Ajustes → Sobre**. Você não precisa definir.
