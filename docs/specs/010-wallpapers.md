# 010 — Planos de fundo e vidro

Status: **aguardando aprovação**. Nada implementado.

## Objetivo

Dar ao vidro algo para revelar: quatro paisagens nativas e superfícies translúcidas ajustáveis, sem mudar marca, componentes ou organização da interface (009).

Fonte: pacote Arauto Landscapes v1.0 (manifesto, imagens WebP, documento de implementação, licença e protótipo).

## Situação atual

- O fundo é um gradiente no `body`; há pouco contraste atrás das superfícies.
- `.glass` usa `backdrop-filter` fixo de 24px. Barra lateral, navegação inferior e player têm regras próprias.
- Preferências do servidor ficam na tabela `settings` (tema, nome, buscador).
- CSS e JS são servidos sem versão no endereço, então um cache (navegador ou Cloudflare) pode misturar arquivos antigos e novos depois de um deploy.

## Proposta

**Opções:** Ember Dunes (padrão), Forest, Alpine Lake, Coastline, Resonance (o fundo atual) e Sólido. Quem já usa o Arauto passa a ver Ember Dunes, porque não tem preferência gravada.

**Ajustes → Aparência → Plano de fundo**

| Controle | Faixa | Padrão |
|---|---|---|
| Fundo | miniaturas com nome | Ember Dunes |
| Escurecimento | 0–80% | 25% |
| Desfoque | 0–40px | 20px |
| Opacidade do vidro | 10–95% | **70%** (o pacote sugere 30%; ver abaixo) |
| Efeitos de vidro | ligado/desligado | ligado |

"Restaurar padrões" mexe só nestes cinco; tema e nome ficam.

**Arquitetura**

- Imagens e `manifest.json` em `public/wallpapers/`. O servidor lê o manifesto para montar as opções, os tamanhos e a posição focal; só aceita identificadores que estão nele.
- Camada fixa de fundo atrás da aplicação, com o escurecimento separado. A imagem não é desfocada.
- A variante é escolhida por CSS: mobile em `(max-width: 720px) and (orientation: portrait)`, desktop no resto. Assim só a imagem ativa é pedida, sem JavaScript.
- Preferências no servidor (`wallpaper`, `dim`, `blur`, `opacity`, `glass`), valendo para todos os aparelhos. Rota `POST /appearance`, com CSRF, validação e limites.
- Com JavaScript, a mudança aparece na hora e é salva em seguida, sem recarregar (a leitura não para). Sem JavaScript, há o botão Salvar.
- Imagens, CSS e JS com versão no endereço (resumo do conteúdo); imagens com cache longo.
- Sem efeitos, sem suporte a `backdrop-filter` ou com `prefers-reduced-transparency`: superfícies opacas.
- Login e autorização usam o mesmo fundo.

## Legibilidade

Medido nas imagens reais, com desfoque de 20px e escurecimento de 25%, no ponto mais desfavorável das quatro (AA pede 4,5:1):

| Opacidade | Escuro: texto / secundário | Claro: texto / secundário atual |
|---|---|---|
| 30% | 4,4 / 2,4 | 1,8 / 1,0 |
| 55% | 7,4 / 4,0 | 4,4 / 1,9 |
| 70% | 10,2 / 5,6 | 7,0 / 3,0 |

- Por isso o padrão proposto é 70%. No tema claro, o texto secundário sobre vidro fica mais escuro, o suficiente para 4,5:1.
- Abaixo de 65% o usuário pode ajustar, com o aviso de que a leitura pode piorar.
- Título e subtítulo ficam fora do vidro; sobre o sol das imagens, branco chega só a 2,5:1. Ganham texto claro e um sombreado local, nos dois temas.

## Licença das imagens (decidir antes de publicar)

O repositório é público: enviar as imagens já é distribuí-las. O pacote registra a licença como pendente. Nenhum arquivo de imagem entra no repositório antes da decisão. A escolha vai para `public/wallpapers/LICENSE.md` e para o manifesto, separada da AGPL do código.

## Critérios de aceite

1. As seis opções aparecem com miniatura e nome; a selecionada é indicada por borda e marca, não só por cor; funciona por teclado.
2. Instalação sem preferência mostra Ember Dunes.
3. A escolha e os quatro ajustes aplicam na hora, persistem após recarregar e valem em outro navegador.
4. "Restaurar padrões" volta aos valores da tabela.
5. Valores fora da faixa ou fundo desconhecido são ajustados ou recusados; um fundo que saiu do manifesto cai no padrão.
6. Desktop e mobile usam a variante certa; na página inicial só a imagem ativa é pedida; miniaturas só carregam em Ajustes.
7. Imagem que falha deixa o fundo sólido; manifesto ausente ou quebrado não derruba a página.
8. O fundo fica nítido nas áreas livres; cartões, barra lateral, navegação e player desfocam o que está atrás.
9. Efeitos desligados: nenhum `backdrop-filter` e superfícies opacas.
10. AA com os padrões, nas quatro paisagens, nos dois temas.
11. Sem rolagem lateral em 320px; retrato e paisagem corretos.
12. Nenhuma requisição externa; nenhuma animação de desfoque; CSS, JS e fonte continuam abaixo de 120 KB (imagens à parte, cerca de 770 KB no total).
13. Cota, atalhos, busca, login, histórico, player e conector sem regressão.

## Plano de testes

RSpec, escritos antes e falhando:

- `wallpaper_spec.rb`: manifesto e arquivos conferem (existência, tamanho); padrão; salvar, limitar, recusar, restaurar; CSRF e login; preferência antiga ou desconhecida; manifesto quebrado; URLs com versão e cache; miniaturas com `loading="lazy"`; escape.
- Contraste calculado sobre as imagens mais claras e escuras, a partir de amostras guardadas no teste.
- Os 116 testes atuais continuam; se algum precisar mudar, peço antes.

No navegador (fora do CI), com capturas no PR: quatro paisagens, dois temas, 320, 375 e 1280px, retrato e paisagem, requisições de imagem, teclado, efeitos desligados e leitura durante a troca de fundo.

Não dá para testar daqui: desempenho do desfoque em aparelhos reais.

## Fora do escopo

Envio de imagem própria, outras paisagens e troca automática de fundo.
