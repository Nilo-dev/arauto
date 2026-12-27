# 022 — Miniplayer de narração

Status: **aguardando aprovação**. Nada implementado.

## Auditoria

- Já existe uma barra com título, Pausar e Parar, que continua ao trocar de área.
- O texto é lido em trechos de cerca de 200 caracteres.
- A voz do navegador não informa duração nem permite avançar para um ponto.

## Proposta

- A mesma barra, só durante leitura em andamento ou pausada.
- Título e estado ("Lendo" ou "Pausado").
- Progresso por trechos ("trecho 3 de 12"), sem tempo restante.
- Velocidade na barra; vale a partir do próximo trecho.
- "Ver texto" abre a narração no histórico.
- Voltar e avançar um trecho.
- Pausar passa a guardar o trecho e recomeçá-lo ao continuar, porque o pause nativo falha em alguns navegadores (Chrome no Android).
- No celular: uma linha com título, pausar e parar; o resto abre ao tocar.

## Fora do escopo

Continuar tocando com a tela apagada: depende do aparelho e o Arauto não tem como garantir.

## Critérios de aceite

1. A barra não aparece sem leitura.
2. Pausar e continuar retoma o mesmo trecho.
3. Os trechos exibidos correspondem ao que está sendo lido.
4. Controles com nome, por teclado, com 44px.
5. Não cobre o menu nem o fim da página.

## Testes

Navegador com a voz simulada. A leitura real depende de conferência sua no aparelho.

## Documentação

`docs/guides/voices.md`.
