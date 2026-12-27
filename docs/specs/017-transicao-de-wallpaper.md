# 017 — Transição de wallpaper

Status: **aguardando aprovação**. Nada implementado. Primeira da sequência 017–020.

## Auditoria

- Já atendido: só o fundo ativo é baixado na abertura; miniaturas com `loading="lazy"`; variantes desktop e mobile; movimento reduzido.
- Falta: hoje o CSS é trocado antes de a imagem chegar e há um fade de 250 ms sobre uma camada vazia. Na primeira escolha aparece o fundo sólido.

## Proposta

- Duas camadas em `.wallpaper`, com crossfade de 450 ms.
- `Image()` + `decode()` antes de mostrar; sem `decode`, usa o evento `load`.
- Miniatura com estado "carregando" (indicador só depois de 150 ms).
- A última escolha vence; respostas antigas são ignoradas.
- Falha: mantém o fundo anterior, não salva, mostra mensagem com "Tentar de novo".
- Antecipar o download no hover ou foco, com espera de 150 ms; não em conexão com economia de dados.
- Sem download em período ocioso: gasta banda por pouco ganho.

## Critérios de aceite

1. O fundo anterior fica visível até o novo estar decodificado.
2. Nenhum quadro de fundo sólido entre duas fotos.
3. Três cliques rápidos terminam e salvam no terceiro.
4. Com a imagem falhando, fundo e preferência não mudam.
5. Abrir a página baixa uma única imagem grande.
6. Movimento reduzido: troca sem animação.
7. Escurecimento, scrim, vidro e tema iguais aos de hoje.

## Testes

Navegador automatizado: rede atrasada, resposta 500, cliques rápidos, contagem de requisições e movimento reduzido. Capturas antes e depois.

**Decisão para aprovar:** acrescentar `capybara` e `cuprite` (Ruby, sem Node) só no grupo de teste, com Chrome no CI. A imagem do Arauto não muda. Hoje os testes não executam JavaScript.

## Documentação

`docs/guides/appearance.md`.
