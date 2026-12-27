#!/usr/bin/env bash
# Lê a cota com o Claude Code do usuário e entrega ao Arauto pela pasta shared/.
set -uo pipefail

shared="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/shared"
claude="${CLAUDE_BIN:-claude}"

# O pedido sai antes da leitura: um clique durante ela gera outra.
rm -f "$shared/refresh"

tmp="$(mktemp "$shared/.usage.XXXXXX")" || exit 1
trap 'rm -f "$tmp"' EXIT

if timeout 60 "$claude" -p /usage --output-format json --no-session-persistence --strict-mcp-config > "$tmp" \
   && grep -q 'Current session:\|Current week' "$tmp"; then
  chmod 644 "$tmp"
  mv -f "$tmp" "$shared/usage.json"
  rm -f "$shared/failed"
else
  echo "Não consegui ler a cota. Teste com: claude -p /usage" >&2
  rm -f "$shared/failed"
  : > "$shared/failed"
  exit 1
fi
