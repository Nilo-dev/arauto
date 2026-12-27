# 008 — Campo de busca e endereço

Issue: #13

## Objetivo
Abrir a página inicial e já sair digitando.

## Critérios de aceite
- Há um campo no topo, com foco automático
- Um endereço abre o site: com http(s), domínio com ponto, localhost, IP ou nome:porta
- Qualquer outro texto vira busca; começar com "?" força a busca
- Só http e https são abertos como endereço
- O buscador é escolhido na página: Google (padrão), DuckDuckGo, Brave Search ou outro
- O endereço de outro buscador precisa ser http(s) e conter %s
- O termo pesquisado não vai na URL do Arauto
- README explica como definir a página inicial

## Fora do escopo
Extensão de navegador e sugestões de busca.
