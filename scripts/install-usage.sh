#!/usr/bin/env bash
# Instala a leitura da cota: a cada 10 minutos e quando o botão "Atualizar" é usado.
set -euo pipefail

unit_dir="${UNIT_DIR:-/etc/systemd/system}"
systemctl="${SYSTEMCTL:-systemctl}"
chgrp="${CHGRP:-chgrp}"
user="${SUDO_USER:-}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
shared="$root/shared"

if [ -z "$user" ] || [ "$user" = "root" ]; then
  echo "Rode com sudo a partir do seu usuário: sudo ./scripts/install-usage.sh" >&2
  exit 1
fi

claude="${CLAUDE_BIN:-$(sudo -u "$user" -i bash -ic 'command -v claude' 2>/dev/null | tail -n 1 || true)}"
if [ ! -x "$claude" ]; then
  echo "Não encontrei o Claude Code. Informe o caminho (veja com: command -v claude):" >&2
  echo "  sudo CLAUDE_BIN=/caminho/do/claude ./scripts/install-usage.sh" >&2
  exit 1
fi

mkdir -p "$shared"
# O contêiner roda como o grupo 1000 e precisa criar o pedido de leitura aqui.
"$chgrp" 1000 "$shared"
chmod 775 "$shared"

cat > "$unit_dir/arauto-usage.service" <<UNIT
[Unit]
Description=Lê a cota do Claude para o Arauto
After=network-online.target
Wants=network-online.target
StartLimitIntervalSec=0

[Service]
Type=oneshot
User=$user
Environment="CLAUDE_BIN=$claude"
Environment="PATH=$(dirname "$claude"):/usr/local/bin:/usr/bin:/bin"
ExecStart=/bin/bash "$root/scripts/usage.sh"
UNIT

cat > "$unit_dir/arauto-usage.timer" <<UNIT
[Unit]
Description=Lê a cota do Claude de tempos em tempos

[Timer]
OnBootSec=1min
OnUnitActiveSec=10min

[Install]
WantedBy=timers.target
UNIT

cat > "$unit_dir/arauto-usage.path" <<UNIT
[Unit]
Description=Atende o botão Atualizar da cota

[Path]
PathExists=$shared/refresh

[Install]
WantedBy=paths.target
UNIT

: > "$shared/enabled"
"$systemctl" daemon-reload
"$systemctl" enable --now arauto-usage.timer arauto-usage.path
"$systemctl" start arauto-usage.service \
  || echo "A primeira leitura falhou. Veja: journalctl -u arauto-usage.service" >&2
echo "Pronto. Recarregue a página do Arauto."
