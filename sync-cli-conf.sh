#!/usr/bin/env bash
# Sync tmux and ghostty configs between this repo and the live locations.
#
#   ./sync-cli-conf.sh            repo -> live (apply, asks first)
#   ./sync-cli-conf.sh -y         repo -> live, no prompt
#   ./sync-cli-conf.sh capture    live -> repo (grab edits made on another box)
#   ./sync-cli-conf.sh -n         show what would change, touch nothing
#
# Live targets:
#   ~/.tmux.conf
#   ~/Library/Application Support/com.mitchellh.ghostty/config.ghostty  (macOS)
#   ${XDG_CONFIG_HOME:-~/.config}/ghostty/config                       (Linux)
#
# Overwrites the whole file. The previous live file is copied to
# ~/.local/state/conf-sync/<timestamp>/ first.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/conf-sync"

if [[ "${OSTYPE:-}" == darwin* ]]; then
  GHOSTTY_TARGET="$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
else
  GHOSTTY_TARGET="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config"
fi

NAMES=(tmux ghostty)
REPO_FILES=("$REPO_DIR/tmux.conf" "$REPO_DIR/ghostty.conf")
LIVE_FILES=("$HOME/.tmux.conf" "$GHOSTTY_TARGET")

MODE=apply
DRY=0
YES=0

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
sync-cli-conf.sh - sync tmux and ghostty configs between this repo and live paths

  ./sync-cli-conf.sh              repo -> live (asks before each overwrite)
  ./sync-cli-conf.sh -y           repo -> live, no prompt
  ./sync-cli-conf.sh capture      live -> repo (grab edits made on another box)
  ./sync-cli-conf.sh -n           show what would change, write nothing

Targets:
  ~/.tmux.conf
  ~/Library/Application Support/com.mitchellh.ghostty/config.ghostty   (macOS)
  ${XDG_CONFIG_HOME:-~/.config}/ghostty/config                        (Linux)

Whole files are overwritten; the previous live file is copied to
~/.local/state/conf-sync/<timestamp>/ first.
EOF
}

for arg in "$@"; do
  case "$arg" in
    apply|push)   MODE=apply ;;
    capture|pull) MODE=capture ;;
    -n|--dry-run) DRY=1 ;;
    -y|--yes)     YES=1 ;;
    -h|--help)    usage; exit 0 ;;
    *) printf 'unknown argument: %s\n' "$arg" >&2; exit 2 ;;
  esac
done

for f in "${REPO_FILES[@]}"; do
  [[ -f "$f" ]] || die "missing repo file: $f"
done

if [[ $MODE == capture ]]; then
  FROM=("${LIVE_FILES[@]}")
  TO=("${REPO_FILES[@]}")
  VERB="live -> repo"
else
  FROM=("${REPO_FILES[@]}")
  TO=("${LIVE_FILES[@]}")
  VERB="repo -> live"
fi

CHANGED=0

for i in "${!NAMES[@]}"; do
  name="${NAMES[$i]}"
  from="${FROM[$i]}"
  to="${TO[$i]}"

  if [[ ! -f "$from" ]]; then
    printf '%-8s skip: %s does not exist\n' "$name" "$from"
    continue
  fi

  if [[ -f "$to" ]] && cmp -s "$from" "$to"; then
    printf '%-8s unchanged\n' "$name"
    continue
  fi

  CHANGED=1
  printf '%-8s %s (%s)\n' "$name" "$VERB" "$to"

  if [[ -f "$to" ]]; then
    diff -u "$to" "$from" | sed -e '1,2d' | sed -n '1,60p' | sed 's/^/         /' || true
  else
    printf '         target missing, will be created\n'
  fi

  if [[ $DRY -eq 1 ]]; then
    continue
  fi

  if [[ $YES -eq 0 ]]; then
    printf '         overwrite? [y/N] '
    read -r answer
    printf '\n'
    case "$answer" in
      y|Y|yes) ;;
      *) printf '         skipped\n'; continue ;;
    esac
  fi

  mkdir -p "$(dirname "$to")"
  if [[ -f "$to" ]]; then
    backup_dir="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$backup_dir"
    cp "$to" "$backup_dir/$(basename "$to")"
    printf '         backup: %s\n' "$backup_dir/$(basename "$to")"
  fi
  cp "$from" "$to"
done

if [[ $CHANGED -eq 0 ]]; then
  printf 'nothing to do\n'
  exit 0
fi

if [[ $DRY -eq 1 ]]; then
  printf 'dry run, nothing written\n'
  exit 0
fi

if [[ $MODE == apply ]]; then
  if tmux info >/dev/null 2>&1; then
    if tmux source-file "$HOME/.tmux.conf" 2>/dev/null; then
      printf 'tmux     reloaded running server\n'
    else
      printf 'tmux     reload failed, run: tmux source-file ~/.tmux.conf\n'
    fi
  else
    printf 'tmux     no server running, config loads next start\n'
  fi
  printf 'ghostty  reload with cmd+shift+, (or restart; fonts/theme load at startup)\n'
fi