#!/usr/bin/env bash
# Личные утилиты из этого репо: симлинки в ~/.local/bin и ~/.config/systemd/user.
#   ./install.sh              — только симлинки
#   ./install.sh --enable     — плюс запустить сервер артефактов
#   ./install.sh --uninstall  — убрать симлинки
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin="$HOME/.local/bin"
unit="$HOME/.config/systemd/user"

link() {
  mkdir -p "$(dirname "$2")"
  if [ -L "$2" ]; then
    rm -f "$2"
  elif [ -e "$2" ]; then
    mv "$2" "$2.bak"
    echo "backup: $2.bak"
  fi
  ln -s "$1" "$2"
  echo "linked: $2 -> $1"
}

case "${1:-}" in
  -h|--help)
    sed -n '2,5p' "$0"
    exit 0
    ;;
  --uninstall)
    rm -f "$bin/artifacts" "$unit/artifacts.service" \
      "$HOME/.config/opencode/opencode.jsonc" \
      "$HOME/.config/opencode/skills/artifact/SKILL.md" \
      "$HOME/.config/opencode/skills/artifact/template.html"
    systemctl --user daemon-reload 2>/dev/null || true
    echo "removed: artifacts symlinks"
    exit 0
    ;;
esac

link "$repo/.local/bin/artifacts" "$bin/artifacts"
link "$repo/.config/systemd/user/artifacts.service" "$unit/artifacts.service"
link "$repo/.config/opencode/opencode.jsonc" "$HOME/.config/opencode/opencode.jsonc"
link "$repo/.config/opencode/skills/artifact/SKILL.md" "$HOME/.config/opencode/skills/artifact/SKILL.md"
link "$repo/.config/opencode/skills/artifact/template.html" "$HOME/.config/opencode/skills/artifact/template.html"
systemctl --user daemon-reload

if [ "${1:-}" = "--enable" ]; then
  systemctl --user enable --now artifacts.service
  echo "server: $(systemctl --user is-active artifacts.service)"
fi
