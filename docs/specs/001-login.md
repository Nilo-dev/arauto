# 001 — Login só com senha

## Problema
O login padrão do navegador pede usuário e senha, mas o Arauto só tem senha. Quem instala não sabe o que digitar.

## Comportamento esperado
Com `ARAUTO_PASSWORD` definida:

1. Abrir a página sem sessão leva a `/login`, que tem um único campo: a senha.
2. A senha certa abre a página. A errada mostra "Senha incorreta." na mesma tela.
3. Nenhuma rota que lê ou altera dados funciona sem sessão.
4. A sessão dura 30 dias e sobrevive a reinícios do servidor, mesmo sem `ARAUTO_SECRET`.
5. Trocar a senha encerra as sessões abertas.
6. Há um botão "Sair".
7. Depois de 10 senhas erradas em um minuto, novas tentativas são recusadas até o minuto passar.
8. O formulário de login exige o token CSRF.

Sem `ARAUTO_PASSWORD`, a página fica aberta e não mostra "Sair".

## Fora do escopo
Vários usuários, recuperação de senha e OAuth (virá com o conector MCP).
