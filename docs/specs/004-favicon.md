# 004 — Ícone dos atalhos

## Critérios de aceite
1. Cada atalho mostra o ícone do site.
2. O servidor busca o ícone no próprio site (o declarado na página ou `/favicon.ico`), sem serviço de terceiros.
3. O ícone fica guardado; se não houver, só tenta de novo depois de um dia.
4. Só imagens são aceitas, com limite de 500 KB, e são servidas sem poder executar script.
5. A busca não atrasa o salvamento nem a abertura da página, e desiste de site lento.
6. Atalhos já existentes também ganham ícone. Sem ícone, o atalho aparece só com o nome.
7. Sites da rede local funcionam (uso comum em home lab).

## Segurança
Só quem está logado cria atalhos, e portanto escolhe quais endereços o servidor acessa.
