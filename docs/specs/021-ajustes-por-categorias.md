# 021 — Ajustes por categorias

Status: **aguardando aprovação**. Nada implementado.

## Auditoria

- Ajustes é uma página longa com sete blocos: Integrações, Voz e narração, Aparência e saudação, Plano de fundo, Atalhos, Buscador e Geral.
- O botão de ajustes no cabeçalho repete o item do menu em qualquer tamanho de tela.
- Não há número de versão no projeto.

## Proposta

| Categoria | Conteúdo |
|---|---|
| Geral | Seu nome; como usar como página inicial |
| Aparência | Tema, plano de fundo e vidro |
| Atalhos e pesquisa | Atalhos e buscador |
| Voz e narração | Voz e velocidade |
| Integrações | Claude |
| Acessibilidade | Reduzir movimento e aumentar contraste |
| Sobre | Versão, documentação, GitHub, licença, créditos, reportar problema |

- **Computador:** lista de categorias ao lado do conteúdo.
- **Celular:** lista de categorias; cada uma abre sua tela, com "Voltar".
- Endereços `#ajustes/aparencia`: o botão voltar do navegador funciona, sem recarregar e sem parar a narração. `#ajustes` continua valendo.
- Acessibilidade soma às preferências do sistema, nunca as desliga, e vale por navegador.
- O botão de ajustes do cabeçalho sai: o menu já cumpre a função.
- Versão: o commit em execução, lido do repositório na atualização; sem ele, "desenvolvimento".
- **Háptico fica fora:** o iPhone não oferece a API no navegador, e o ganho é pequeno.

## Critérios de aceite

1. Toda configuração de hoje continua existindo, com os mesmos campos e endpoints.
2. Os atalhos "Editar", "Adicionar" e "Não conectado" abrem a categoria certa.
3. Funciona por teclado, com a categoria atual anunciada.
4. Sem rolagem lateral em 320px.
5. Sem JavaScript, todos os blocos aparecem, como hoje.

## Testes

RSpec para a marcação; navegador para navegação, voltar, foco e 320px.

## Documentação

Caminhos "Ajustes → …" nos artigos e capturas.
