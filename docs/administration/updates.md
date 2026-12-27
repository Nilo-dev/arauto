# Atualizar o Arauto

## Manual

Na pasta do Arauto:

```sh
git pull
docker compose up -d --build
```

## Saber a versão

Em **Ajustes → Sobre** aparece o commit em execução quando a atualização é automática. Numa atualização manual aparece "desenvolvimento"; para mostrar o commit, use:

```sh
ARAUTO_VERSION=$(git rev-parse --short HEAD) docker compose up -d --build
```

## Automática (opcional)

Linux com systemd. O servidor passa a conferir a `main` a cada 2 minutos.

> **Segurança:** com isso ligado, quem faz merge na `main` executa código no seu servidor. A atualização não espera os testes automáticos terminarem.

Seu usuário precisa usar o Docker sem `sudo`.

```sh
sudo ./scripts/install-auto-update.sh
```

Acompanhe com `journalctl -u arauto-update.service`. Para desligar:

```sh
sudo systemctl disable --now arauto-update.timer
```

Se a cópia local tiver mudanças que divergem da `main`, ou estiver em outra branch, nada é alterado.
