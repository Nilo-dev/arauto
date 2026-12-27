---
title: "Mostrar o uso da assinatura na página"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/integrations/claude/usage-limits.md
---
## Cota do Claude

Opcional. Mostra o uso da sessão de 5 horas e da semana, com o botão **Atualizar**. O limite é o mesmo para o chat e o Claude Code.

O servidor pergunta ao Claude Code (`claude -p /usage`), que responde sem chamar o modelo, ou seja, sem gastar cota. O login é feito no próprio Claude Code: o Arauto não vê o seu token.

## Antes de começar

Um servidor Linux com systemd e um plano pago do Claude.

## Passos

1. [Instale o Claude Code](https://code.claude.com/docs/en/setup) no servidor, com o mesmo usuário que roda o Arauto.
2. Faça o login. Funciona por SSH: abra o link no celular ou no computador, autorize e cole o código no terminal. Se o link quebrar em várias linhas, alargue o terminal antes.

   ```sh
   claude auth login
   ```

3. Confira se aparecem os percentuais:

   ```sh
   claude -p /usage --output-format json
   ```

4. Ligue a leitura, a partir da pasta do Arauto:

   ```sh
   sudo ./scripts/install-usage.sh
   ```

## Resultado esperado

Recarregue a página: os percentuais aparecem no Início, lidos a cada 10 minutos.

## Se der errado

- A instalação não encontrou o Claude Code: informe o caminho com `sudo CLAUDE_BIN=$(command -v claude) ./scripts/install-usage.sh`.
- **A última leitura falhou:** veja `journalctl -u arauto-usage.service`; em geral o login venceu.
- A resposta do `/usage` não é um formato documentado: uma atualização do Claude Code pode quebrar a leitura.

## Desligar

```sh
sudo systemctl disable --now arauto-usage.timer arauto-usage.path && rm shared/enabled
```
