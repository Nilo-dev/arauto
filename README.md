# Arauto

Página inicial para o navegador, hospedada por você: atalhos e textos narrados em voz alta.

Projeto comunitário, em fase inicial e sem garantia de suporte.

## O que já faz

- Atalhos configuráveis
- Colar um texto, guardar no histórico e ouvir
- Escolha de voz e velocidade, com pausar e parar
- Senha para proteger a página

A leitura usa as vozes do próprio navegador ou do sistema. A qualidade varia entre aparelhos, algumas vozes enviam o texto a um serviço do fabricante, e no celular a leitura pode parar com a tela apagada.

## Próximos passos

- Conector MCP, para o Claude enviar textos direto ao histórico
- Cota do Claude na página, coletada pelo Claude Code

## Instalação

```sh
git clone https://github.com/Nilo-dev/arauto.git
cd arauto
cp .env.example .env   # edite a senha
docker compose up -d --build
```

No pedido de login, o usuário pode ser qualquer um.

### Onde acessar

- **Na própria máquina:** `http://localhost:9292`
- **De outro aparelho da sua rede** (servidor em casa, por exemplo): coloque `ARAUTO_BIND=0.0.0.0` no `.env`, rode `docker compose up -d` e abra `http://IP-DO-SERVIDOR:9292`. Sem essa mudança a conexão é recusada.
- **Pela internet:** coloque um proxy ou túnel com HTTPS na frente.

A senha usa autenticação básica: em HTTP ela trafega sem criptografia. Use HTTP só em uma rede em que você confia e nunca exponha a porta direto na internet.

## Desenvolvimento

```sh
bundle install
bundle exec rspec
bundle exec rackup
```

## Licença

[AGPL-3.0](LICENSE)
