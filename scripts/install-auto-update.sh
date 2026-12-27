#!/usr/bin/env bash
# Instala o timer do systemd que roda scripts/update.sh a cada 2 minutos.
set -euo pipefail

unit_dir="${UNIT_DIR:-/etc/systemd/system}"
systemctl="${SYSTEMCTL:-systemctl}"
user="${SUDO_USER:-}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ -z "$user" ] || [ "$user" = "root" ]; then
  echo "Rode com sudo a partir do seu usuário: sudo ./scripts/install-auto-update.sh" >&2
  exit 1
fi

cat > "$unit_dir/arauto-update.service" <<UNIT
[Unit]
Description=Atualiza o Arauto
After=network-online.target docker.service
Wants=network-online.target

[Service]
Type=oneshot
User=$user
ExecStart=/bin/bash "$root/scripts/update.sh"
UNIT

cat > "$unit_dir/arauto-update.timer" <<UNIT
[Unit]
Description=Procura atualizações do Arauto

[Timer]
OnBootSec=2min
OnUnitActiveSec=2min

[Install]
WantedBy=timers.target
UNIT

"$systemctl" daemon-reload
"$systemctl" enable --now arauto-update.timer
echo "Pronto. Acompanhe com: journalctl -u arauto-update.service"
