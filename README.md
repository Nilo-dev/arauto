# Arauto

Página inicial para o navegador, hospedada por você: atalhos e textos narrados em voz alta.

Projeto comunitário, em fase inicial e sem garantia de suporte.

## O que já faz

- Atalhos configuráveis
- Colar um texto, guardar no histórico e ouvir
- Escolha de voz e velocidade, com pausar e parar
- Tela de login só com senha

A leitura usa as vozes do próprio navegador ou do sistema. A qualidade varia entre aparelhos, algumas vozes enviam o texto a um serviço do fabricante, e no celular a leitura pode parar com a tela apagada.

## Próximos passos

- Conector MCP, para o Claude enviar textos direto ao histórico
- Cota do Claude na página, coletada pelo Claude Code

## Instalação

**1. Baixe o projeto**

```sh
git clone https://github.com/Nilo-dev/arauto.git
cd arauto
cp .env.example .env
```

**2. Crie sua senha:** abra o arquivo `.env` e troque o valor de `ARAUTO_PASSWORD`.

**3. Escolha de onde vai acessar**, ainda no `.env`:

| Você quer acessar | `ARAUTO_BIND` | Endereço |
| --- | --- | --- |
| Só na própria máquina | `127.0.0.1` (padrão) | `http://localhost:9292` |
| De outros aparelhos da sua rede | `0.0.0.0` | `http://IP-DO-SERVIDOR:9292` |

**4. Suba**

```sh
docker compose up -d --build
```

**5. Entre com a senha do passo 2.** Não há nome de usuário.

Para acessar pela internet, coloque um proxy ou túnel com HTTPS na frente. Em HTTP a senha trafega sem criptografia: use só em uma rede em que você confia e nunca exponha a porta direto na internet.

## Atualização

Manual:

```sh
git pull
docker compose up -d --build
```

Automática (opcional, Linux com systemd): o servidor passa a conferir a `main` a cada 2 minutos.

```sh
sudo ./scripts/install-auto-update.sh
```

Seu usuário precisa usar o Docker sem `sudo`. Com isso ligado, quem faz merge na `main` executa código no seu servidor. Para desligar: `sudo systemctl disable --now arauto-update.timer`.

## Desenvolvimento

```sh
bundle install
bundle exec rspec
bundle exec rackup
```

## Licença

[AGPL-3.0](LICENSE)
