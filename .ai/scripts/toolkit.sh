#!/usr/bin/env bash
# Toolkit manager — installs / updates / checks the AI toolkit declared in
# .ai/toolkit.json (marketplaces, plugins, MCP servers).
#
#   .ai/scripts/toolkit.sh install [--optional]   # add marketplaces + install plugins
#   .ai/scripts/toolkit.sh update                 # refresh + update installed plugins
#   .ai/scripts/toolkit.sh check                  # refresh marketplace caches, advise
#   .ai/scripts/toolkit.sh list                   # show the manifest
set -uo pipefail

ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
MANIFEST="$ROOT/.ai/toolkit.json"
[ -f "$MANIFEST" ] || { echo "no manifest at $MANIFEST"; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "jq required (brew install jq)"; exit 1; }
command -v claude >/dev/null 2>&1 || { echo "claude CLI not found"; exit 1; }

add_marketplaces() {
  echo "→ marketplaces"
  jq -r '.marketplaces | to_entries[] | "\(.key)\t\(.value)"' "$MANIFEST" |
  while IFS=$'\t' read -r name repo; do
    claude plugin marketplace add "$repo" >/dev/null 2>&1 \
      && echo "  ✓ $name ($repo)" \
      || echo "  • $name already present or failed ($repo)"
  done
}

plugin_rows() {  # $1 = core|optional  → "plugin\tmarketplace"
  jq -r --arg t "$1" '.plugins[$t][] | "\(.plugin)\t\(.marketplace)"' "$MANIFEST"
}

cmd_install() {
  local want_optional=0
  [ "${1:-}" = "--optional" ] && want_optional=1
  add_marketplaces
  echo "→ core plugins"
  plugin_rows core | while IFS=$'\t' read -r plugin market; do
    claude plugin install "$plugin@$market" --scope user >/dev/null 2>&1 \
      && echo "  ✓ $plugin@$market" || echo "  • $plugin@$market (already installed / failed)"
  done
  if [ "$want_optional" = 1 ]; then
    echo "→ optional plugins"
    plugin_rows optional | while IFS=$'\t' read -r plugin market; do
      claude plugin install "$plugin@$market" --scope user >/dev/null 2>&1 \
        && echo "  ✓ $plugin@$market" || echo "  • $plugin@$market (already installed / failed)"
    done
  fi
  echo "→ MCP servers"
  jq -r '.mcpServers.core[] | "  chrome/core: \(.name) — \(.purpose)"' "$MANIFEST"
  echo "  (MCP is configured per-project via .mcp.json — copy .mcp.json.template if you haven't)"
  echo "Done. Restart the agent session to load newly installed plugins."
}

cmd_update() {
  echo "→ refreshing marketplace caches"
  claude plugin marketplace update >/dev/null 2>&1 || true
  echo "→ updating installed plugins"
  { plugin_rows core; plugin_rows optional; } | while IFS=$'\t' read -r plugin market; do
    claude plugin update "$plugin@$market" >/dev/null 2>&1 \
      && echo "  ✓ $plugin@$market" || echo "  • $plugin@$market (not installed / already latest)"
  done
  echo "Done. Restart the agent session to apply updates."
}

cmd_check() {
  echo "→ refreshing marketplace caches (read-only advisory)"
  claude plugin marketplace update >/dev/null 2>&1 || true
  echo "Caches refreshed. Installed plugins:"
  claude plugin list 2>/dev/null | grep -E "❯|Version" || true
  echo "Run '.ai/scripts/toolkit.sh update' to apply any newer versions."
}

cmd_list() {
  echo "Marketplaces:";  jq -r '.marketplaces | to_entries[] | "  \(.key) → \(.value)"' "$MANIFEST"
  echo "Core plugins:";  jq -r '.plugins.core[] | "  \(.plugin)@\(.marketplace) — \(.purpose)"' "$MANIFEST"
  echo "Optional plugins:"; jq -r '.plugins.optional[] | "  \(.plugin)@\(.marketplace) — \(.purpose)"' "$MANIFEST"
  echo "MCP (core):";    jq -r '.mcpServers.core[] | "  \(.name) — \(.purpose)"' "$MANIFEST"
  echo "MCP (optional):"; jq -r '.mcpServers.optional[] | "  \(.name) — \(.purpose)"' "$MANIFEST"
}

case "${1:-}" in
  install) shift; cmd_install "${1:-}" ;;
  update)  cmd_update ;;
  check)   cmd_check ;;
  list)    cmd_list ;;
  *) echo "usage: toolkit.sh {install [--optional]|update|check|list}"; exit 1 ;;
esac
