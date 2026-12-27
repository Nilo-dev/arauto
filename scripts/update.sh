#!/usr/bin/env bash
# Atualiza a instalação quando há commit novo em origin/main.
set -euo pipefail

# Tudo dentro de uma função: o próprio script pode mudar durante o git merge.
main() {
  cd "$(dirname "${BASH_SOURCE[0]}")/.."

  exec 9>.update.lock
  flock -n 9 || exit 0

  if [ "$(git rev-parse --abbrev-ref HEAD)" != "main" ]; then
    echo "A cópia não está na branch main; nada foi alterado." >&2
    exit 1
  fi

  git fetch --quiet origin main
  if ! git merge --quiet --ff-only origin/main; then
    echo "A cópia local divergiu de origin/main; nada foi alterado." >&2
    exit 1
  fi

  local head
  head="$(git rev-parse HEAD)"
  if [ -f .deployed ] && [ "$(cat .deployed)" = "$head" ]; then
    exit 0
  fi

  echo "Atualizando para $head"
  ARAUTO_VERSION="$(git rev-parse --short HEAD)" docker compose up -d --build
  echo "$head" > .deployed
}

main
exit
