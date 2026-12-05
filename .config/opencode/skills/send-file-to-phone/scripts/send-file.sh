#!/usr/bin/env bash
# Send files to a Tailnet peer over Taildrop.
# Usage: send-file.sh <file...> [--to <peer>]
set -euo pipefail

PEER=""
FILES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --to)
      [[ $# -ge 2 ]] || { echo "error: --to needs a peer name" >&2; exit 2; }
      PEER="$2"; shift 2 ;;
    -h|--help)
      sed -n '2,3p' "$0" | sed 's/^# //'; exit 0 ;;
    *)
      FILES+=("$1"); shift ;;
  esac
done

if [[ ${#FILES[@]} -eq 0 ]]; then
  echo "usage: send-file.sh <file...> [--to <peer>]" >&2
  exit 2
fi

for f in "${FILES[@]}"; do
  [[ -e "$f" ]] || { echo "error: no such file: $f" >&2; exit 2; }
done

if ! tailscale status >/dev/null 2>&1; then
  echo "error: tailscale is not running" >&2
  exit 1
fi

if [[ -z "$PEER" ]]; then
  mapfile -t targets < <(tailscale file cp --targets 2>/dev/null | awk -F'\t' 'NF >= 2 { print $2 }')
  if [[ ${#targets[@]} -eq 0 ]]; then
    echo "error: no Taildrop targets online (is the phone on Tailscale?)" >&2
    exit 1
  fi
  if [[ ${#targets[@]} -gt 1 ]]; then
    echo "error: multiple Taildrop targets; choose one with --to:" >&2
    printf '  %s\n' "${targets[@]}" >&2
    exit 1
  fi
  PEER="${targets[0]}"
fi

echo "sending ${#FILES[@]} file(s) to ${PEER} ..."
if ! tailscale file cp "${FILES[@]}" "${PEER}:"; then
  echo "error: taildrop failed (check --operator / phone online)" >&2
  exit 1
fi

# Received-by-peer is not observable locally; exit 0 means queued on the peer.
echo "queued on ${PEER}. Check the Tailscale app -> Files/Receive on the phone."
