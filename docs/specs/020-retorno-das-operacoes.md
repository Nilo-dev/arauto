# 020 — Retorno das operações

Status: **aguardando aprovação**. Nada implementado. Depende de 019.

## Auditoria

- Sem recarregar: narrações e plano de fundo.
- **Recarregam a página, e interrompem a narração em curso:** atualizar cota, atalhos, buscador, tema e nome, desconectar.
- Avisos vão para `#status` e `#error`, sem padrão.

## Proposta

- Esses formulários passam a enviar sem recarregar, com os mesmos endpoints; sem JavaScript, como hoje.
- Toasts de sucesso, informação, aviso e erro, com ícone, leitor de tela e no máximo três. Erro não some sozinho.
- Carregamento no próprio botão; indicador após 150 ms; envio repetido ignorado.
- Cota: valores anteriores ficam, barras animam, dado antigo e recém-lido se distinguem, erro oferece nova tentativa.
- Sem conexão: aviso com "Tentar de novo".
- Sem skeletons: o conteúdo já chega pronto do servidor.
- O toast aceita uma ação, mas **desfazer remoção fica fora**: exigiria mudar como os dados são apagados.

## Critérios de aceite

1. Nenhuma ação dos ajustes interrompe a narração.
2. Dois cliques em "Atualizar" geram uma requisição.
3. Falha preserva os dados e o texto digitado.
4. Erros de formulário continuam junto do contexto.
5. Toast não cobre o player nem a navegação.

## Testes

RSpec para os endpoints; navegador para falha de rede, cliques repetidos e narração em curso.

## Documentação

`docs/integrations/claude/usage-limits.md` e `docs/troubleshooting/`.
