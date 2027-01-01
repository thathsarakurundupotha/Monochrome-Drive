#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.config/hypr/hypridle.conf"
STATE_DIR="$HOME/.local/state/monochrome"
STATE_FILE="$STATE_DIR/autolock"
BLOCK_FILE="$SCRIPT_DIR/autolock-block.conf"
MARKER_BEGIN="# >>> monochrome autolock >>>"
MARKER_END="# <<< monochrome autolock <<<"

mkdir -p "$STATE_DIR"

read_state() {
    if [[ -f "$STATE_FILE" ]]; then
        cat "$STATE_FILE"
    else
        echo 0
    fi
}

write_state() {
    printf '%s\n' "$1" > "$STATE_FILE"
}

replace_block() {
    local enabled="$1"
    python3 - "$CONFIG" "$MARKER_BEGIN" "$MARKER_END" "$BLOCK_FILE" "$enabled" <<'PY'
import sys

path, begin, end, block_file, enabled = sys.argv[1:6]
with open(path, encoding="utf-8") as f:
    text = f.read()

start = text.find(begin)
if start == -1:
    raise SystemExit("missing start marker in " + path)
endmark = text.find(end, start + len(begin))
if endmark == -1:
    raise SystemExit("missing end marker in " + path)
endmark += len(end)

if enabled == "1":
    with open(block_file, encoding="utf-8") as f:
        block = f.read().strip("\n")
    replacement = begin + "\n" + block + "\n" + end
else:
    replacement = begin + "\n" + end

text = text[:start] + replacement + text[endmark:]
with open(path, "w", encoding="utf-8") as f:
    f.write(text)
PY
}

restart_hypridle() {
    if systemctl --user is-active --quiet hypridle 2>/dev/null; then
        systemctl --user restart hypridle
    else
        pkill -x hypridle 2>/dev/null || true
        sleep 0.3
        setsid hypridle >/dev/null 2>&1 < /dev/null &
    fi
}

case "${1:-status}" in
    status)
        echo "$(read_state)"
        ;;
    toggle)
        if [[ "$(read_state)" == "1" ]]; then
            replace_block 0
            write_state 0
        else
            replace_block 1
            write_state 1
        fi
        restart_hypridle
        echo "$(read_state)"
        ;;
    *)
        echo "usage: $0 [status|toggle]" >&2
        exit 2
        ;;
esac
