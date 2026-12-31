#!/usr/bin/env bash
# Build and install the pam-cli helper setuid root.
#
# PAM password verification needs to read /etc/shadow, which is root-only,
# so the helper must run as root (like su/sudo). Run this with sudo once:
#   sudo /path/to/monochrome/pam-cli/install.sh
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$HERE/pam-cli.c"
DEST="/usr/local/bin/pam-cli"

command -v gcc >/dev/null || { echo "error: gcc not found" >&2; exit 1; }
pkg-config --exists pam || { echo "error: libpam headers not found (install 'pam')" >&2; exit 1; }

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
gcc -O2 -Wall -o "$tmp" "$SRC" -lpam

install -m 0755 -o root -g root "$tmp" "$DEST"
chmod 4755 "$DEST" # setuid root: required to read /etc/shadow
echo "Installed $DEST (setuid root)"