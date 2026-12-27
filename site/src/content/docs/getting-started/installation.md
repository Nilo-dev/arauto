---
title: "Instalar o Arauto"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/getting-started/installation.md
---
## Antes de começar

Um computador ou servidor com `git` e Docker (com o Compose).

## Passos

1. Baixe o projeto:

   ```sh
   git clone https://github.com/Nilo-dev/arauto.git
   cd arauto
   cp .env.example .env
   ```

2. Abra o arquivo `.env` e troque o valor de `ARAUTO_PASSWORD` pela sua senha.

3. Ainda no `.env`, escolha de onde vai acessar:

   | Você quer acessar | `ARAUTO_BIND` | Endereço |
   | --- | --- | --- |
   | Só na própria máquina | `127.0.0.1` (padrão) | `http://localhost:9292` |
   | De outros aparelhos da sua rede | `0.0.0.0` | `http://IP-DO-SERVIDOR:9292` |

4. Suba:

   ```sh
   docker compose up -d --build
   ```

> **Segurança:** em HTTP a senha trafega sem criptografia. Use só em uma rede em que você confia e nunca exponha a porta direto na internet.

## Resultado esperado

O endereço da tabela abre uma tela que pede só a senha. Não há nome de usuário.

## Se der errado

Veja [problemas de conexão](/arauto/troubleshooting/connection/) e [de login](/arauto/troubleshooting/authentication/).

## Próximo passo

[Primeiros passos](/arauto/getting-started/first-steps/). Todas as opções do `.env` estão em [variáveis de ambiente](/arauto/reference/environment/).
