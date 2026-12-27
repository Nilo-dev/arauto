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

## Vozes

A leitura usa as vozes do aparelho e do navegador em que a página está aberta. O servidor não gera áudio, por isso o Arauto é leve e a lista muda de um aparelho para outro.

Se a lista estiver vazia ou sem português, instale uma voz e reabra o navegador. Os nomes dos menus variam entre versões.

- **Linux:** `sudo apt install speech-dispatcher espeak-ng` (Debian e Ubuntu). A voz do eSpeak soa robótica. Em navegadores instalados por Snap ou Flatpak, as vozes podem não aparecer.
- **Windows:** Configurações → Hora e idioma → Fala → Adicionar vozes.
- **Android:** procure "conversão de texto em voz" nas configurações e baixe o português.
- **iPhone e iPad:** Ajustes → Acessibilidade → Conteúdo Falado → Vozes.
- **macOS:** Ajustes do Sistema → Acessibilidade → Conteúdo Falado.

Se mesmo assim não houver vozes, teste outro navegador.

## Conectar o Claude

Com o conector, você pede "envie esse texto pro Arauto" e ele aparece no histórico.

É preciso que o Arauto tenha senha e um endereço público com HTTPS, porque o Claude se conecta a partir dos servidores da Anthropic, não do seu aparelho.

1. No Claude, abra as configurações de conectores e adicione um conector personalizado.
2. Informe o endereço com `/mcp` no final, por exemplo `https://arauto.exemplo.com/mcp`.
3. Conecte, digite a senha do Arauto e clique em **Autorizar**.

Para revogar, use **Desconectar o Claude** na página do Arauto ou troque a senha.

Se a conexão falhar, confira se um firewall ou proteção contra robôs não está bloqueando a faixa de [endereços da Anthropic](https://platform.claude.com/docs/en/api/ip-addresses).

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
