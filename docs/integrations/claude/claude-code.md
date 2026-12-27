# Conectar o Claude Code ao Arauto

> **Não testado por nós ainda.** O Arauto aceita o retorno local que o Claude Code usa.

## Antes de começar

O Arauto com senha e um endereço que o Claude Code alcance, de preferência em HTTPS.

## Passos

1. Adicione o servidor:

   ```sh
   claude mcp add --transport http arauto https://arauto.exemplo.com/mcp
   ```

2. Dentro do Claude Code, use `/mcp` para autenticar.

## Se der errado

Veja [problemas com o Claude](../../troubleshooting/claude.md).
