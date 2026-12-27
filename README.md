# Arauto

Página inicial para o navegador, hospedada por você: atalhos e textos narrados em voz alta.

Projeto comunitário, em fase inicial e sem garantia de suporte.

## O que já faz

- Campo para pesquisar ou abrir um endereço, já com o cursor
- Atalhos configuráveis
- Colar um texto, guardar no histórico e ouvir
- Escolha de voz e velocidade, com pausar e parar
- Tela de login só com senha
- Receber textos direto do Claude, por um conector
- Mostrar a cota da assinatura do Claude (opcional)

A leitura usa as vozes do próprio navegador ou do sistema. A qualidade varia entre aparelhos, algumas vozes enviam o texto a um serviço do fabricante, e no celular a leitura pode parar com a tela apagada.

## Instalação

Você precisa de um computador ou servidor com `git` e Docker (com o Compose).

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

Em HTTP a senha trafega sem criptografia: use só em uma rede em que você confia e nunca exponha a porta direto na internet.

## Acesso pela internet (HTTPS)

Necessário para usar fora de casa e para conectar o claude.ai. Coloque um túnel ou um proxy na frente. Não é preciso abrir porta no roteador quando se usa túnel.

### Cloudflare Tunnel

Com um domínio na Cloudflare, crie um túnel e adicione um nome público (por exemplo `arauto.exemplo.com`). O serviço de destino depende de onde o `cloudflared` roda:

| `cloudflared` | `ARAUTO_BIND` no `.env` | Serviço no túnel |
| --- | --- | --- |
| Instalado direto no servidor | `127.0.0.1` | `http://127.0.0.1:9292` |
| Em um contêiner Docker ou em outra máquina | `0.0.0.0` | `http://IP-DO-SERVIDOR:9292` |

Dentro de um contêiner, `127.0.0.1` é o próprio contêiner, e o resultado é **Bad Gateway**.

### Proxy reverso

O proxy precisa repassar o nome do site e avisar que a conexão é HTTPS. O Caddy já faz isso:

```
arauto.exemplo.com {
  reverse_proxy 127.0.0.1:9292
}
```

No nginx:

```nginx
location / {
  proxy_pass http://127.0.0.1:9292;
  proxy_set_header Host $host;
  proxy_set_header X-Forwarded-Proto $scheme;
}
```

## Plano de fundo

Em **Ajustes → Plano de fundo**, escolha uma das quatro paisagens, o fundo Resonance ou uma cor sólida, e ajuste escurecimento, desfoque e opacidade do vidro. Em aparelho lento, desligue os efeitos de vidro.

As paisagens são [CC0](public/wallpapers/LICENSE.md). O código é AGPL-3.0.

## Usar como página inicial

Defina o endereço do seu Arauto como página inicial do navegador:

- **Chrome e Brave:** Configurações → Na inicialização (ou "Primeiros passos") → Abrir uma página específica.
- **Firefox:** Configurações → Início → URLs personalizadas.

Ao abrir, o cursor já está no campo do topo. Um endereço abre o site; outro texto vira busca, e começar com `?` força a busca. Troque o buscador em **Ajustes → Buscador**.

Na nova aba, os navegadores deixam o cursor na própria barra de endereço. No celular, em geral é preciso tocar no campo para abrir o teclado.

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

Com o conector, você pede "envie esse texto pro Arauto" e ele aparece no histórico. O Claude só consegue **enviar** textos: ele não lê seus atalhos nem o histórico.

Antes de começar:

- O Arauto precisa ter senha (`ARAUTO_PASSWORD`).
- Para o claude.ai, precisa de um endereço público com [HTTPS](#acesso-pela-internet-https), porque a conexão parte dos servidores da Anthropic, não do seu aparelho.
- No plano gratuito do Claude, só é possível ter um conector personalizado.

### claude.ai, app de computador e celular

A página do Arauto mostra o seu endereço em **Conectar o Claude**.

1. No [claude.ai](https://claude.ai/customize/connectors) ou no app de computador, abra **Personalizar → Conectores** e escolha **Adicionar conector personalizado**.
2. Nome: `Arauto`. Endereço: o seu, com `/mcp` e sem barra no final, por exemplo `https://arauto.exemplo.com/mcp`.
3. A tela deve detectar OAuth. Se perguntar como entrar, escolha o login com OAuth, e não a opção sem login.
4. Em **OAuth client**, escolha **Registro automático (DCR)**. A opção de identidade publicada pelo Claude não funciona com o Arauto.
5. Toque em **Adicionar** e, se aparecer, em **Conectar**.
6. Na página do Arauto que abrir, digite a senha (se você ainda não estiver logado) e toque em **Autorizar**.
7. Abra uma conversa nova, confira em **+ → Conectores** se o Arauto está ligado e peça: "envie um texto de teste pro Arauto".
8. Recarregue a página do Arauto. O texto estará no histórico.

O conector fica na sua conta, então depois também vale no app do celular. O Claude pode pedir permissão para usar a ferramenta; você decide se libera sempre.

### Claude Code

Não testado por nós ainda. O Arauto aceita o retorno local que o Claude Code usa:

```sh
claude mcp add --transport http arauto https://arauto.exemplo.com/mcp
```

Depois, dentro do Claude Code, use `/mcp` para autenticar.

### Desconectar

Use **Desconectar o Claude** na página do Arauto ou troque a senha. Depois de 90 dias sem uso, é preciso conectar de novo.

## Cota do Claude

Opcional. Mostra o uso da sessão de 5 horas e da semana, com o botão **Atualizar**. O limite é o mesmo para o chat e o Claude Code.

O servidor pergunta ao Claude Code (`claude -p /usage`), que responde sem chamar o modelo, ou seja, sem gastar cota. O login é feito no próprio Claude Code: o Arauto não vê o seu token.

É preciso um servidor Linux com systemd e um plano pago do Claude.

1. [Instale o Claude Code](https://code.claude.com/docs/en/setup) no servidor, com o mesmo usuário que roda o Arauto.
2. Faça o login. Funciona por SSH: abra o link no celular ou no computador, autorize e cole o código no terminal. Se o link quebrar em várias linhas, alargue o terminal antes.

   ```sh
   claude auth login
   ```

3. Confira se aparecem os percentuais:

   ```sh
   claude -p /usage --output-format json
   ```

4. Ligue a leitura, a partir da pasta do Arauto:

   ```sh
   sudo ./scripts/install-usage.sh
   ```

A página passa a ler a cada 10 minutos. Se a instalação não encontrar o Claude Code, informe o caminho: `sudo CLAUDE_BIN=$(command -v claude) ./scripts/install-usage.sh`.

Se aparecer **A última leitura falhou**, veja `journalctl -u arauto-usage.service`; em geral o login venceu. A resposta do `/usage` não é um formato documentado: uma atualização do Claude Code pode quebrar a leitura.

Para desligar: `sudo systemctl disable --now arauto-usage.timer arauto-usage.path && rm shared/enabled`.

## Solução de problemas

### O Claude mostra erro 403 ao conectar

Quase sempre é um firewall ou proteção contra robôs barrando a Anthropic. Foi o que aconteceu na primeira instalação: uma regra personalizada da Cloudflare bloqueava o `POST /mcp`.

Na Cloudflare, abra **Security → Events**, procure o bloqueio e veja qual serviço o fez.

- **Regra personalizada (Custom rules):** crie uma regra com a expressão abaixo, ação **Skip** (todas as regras personalizadas restantes) e coloque-a **em primeiro lugar**. Troque o domínio pelo seu.

  ```
  (http.host eq "arauto.exemplo.com" and ip.src in {160.79.104.0/21})
  ```

- **Bot Fight Mode (plano gratuito):** não aceita exceção por regra. É preciso desligá-lo para o domínio.

`160.79.104.0/21` é a faixa de [saída da Anthropic](https://platform.claude.com/docs/en/api/ip-addresses), usada por todos os usuários do Claude. A exceção só pula o firewall: a senha e o OAuth continuam valendo.

Se não houver nada nos eventos, confira se o endereço cadastrado não termina em `/mcp/`, com barra.

### Não conecta, sem erro claro

Abra `https://SEU-ENDERECO/.well-known/oauth-authorization-server` no navegador. Deve aparecer um JSON.

- **Endereços começando com `http://` no JSON:** o proxy não está enviando `X-Forwarded-Proto`. Veja [Proxy reverso](#proxy-reverso).
- **Erro 404:** o Arauto está sem senha ou desatualizado.
- **Não carrega:** o problema está no túnel, no proxy ou no DNS.

### Bad Gateway

O túnel ou proxy não alcança o Arauto. Confira com `docker compose ps` e `docker compose logs`, e veja a tabela do [Cloudflare Tunnel](#cloudflare-tunnel).

### ERR_CONNECTION_REFUSED na rede local

`ARAUTO_BIND` está em `127.0.0.1`. Troque para `0.0.0.0` e rode `docker compose up -d`.

### "Muitas tentativas"

Depois de 10 senhas erradas em um minuto, o login pausa. Espere um minuto.

### Esqueci a senha

Ela está no `.env`. Se mudar, rode `docker compose up -d`; isso também desconecta o Claude.

### Nenhuma voz na lista

Veja [Vozes](#vozes).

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
