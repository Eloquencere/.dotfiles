#!/usr/bin/env bash
# Set up OpenCode Browse on a Linux machine.
# Safe to re-run: it skips the download when browse is already installed and
# only regenerates the Brave launcher overrides when they are missing the flag.
set -euo pipefail

say() { printf '\n== %s\n' "$*"; }

# 1. browse binary + OpenCode MCP entry ---------------------------------------
if command -v browse >/dev/null 2>&1 && [ "$(command -v browse)" != "/usr/bin/browse" ]; then
  say "browse already installed: $(browse version 2>/dev/null || echo unknown)"
else
  say "Installing browse (this also adds the MCP entry to OpenCode)"
  curl -fsSL https://opencode.ai/browse/install | bash -s -- --agent opencode
fi

# 2. Brave desktop launcher: hide the chrome.debugger infobar -----------------
if command -v brave-browser-stable >/dev/null 2>&1; then
  say "Adding --silent-debugger-extension-api to Brave launchers"
  mkdir -p "$HOME/.local/share/applications"
  for f in brave-browser.desktop com.brave.Browser.desktop; do
    src="/usr/share/applications/$f"
    dst="$HOME/.local/share/applications/$f"
    [ -f "$src" ] || continue
    if [ -f "$dst" ] && grep -q -- '--silent-debugger-extension-api' "$dst"; then
      echo "  $f: already set"
    else
      sed 's|^Exec=/usr/bin/brave-browser-stable|Exec=/usr/bin/brave-browser-stable --silent-debugger-extension-api|' \
        "$src" > "$dst"
      echo "  $f: written"
    fi
  done
  echo "  (flag applies to all Brave profiles after a full Brave quit/relaunch)"
fi

# 3. Reload OpenCode and report ----------------------------------------------
opencode reload >/dev/null 2>&1 || true
say "Status"
browse status || true

cat <<'EOF'

Next steps:
  1. Install the extension in each browser profile you want agents to use:
     https://chromewebstore.google.com/detail/mfnicocicmmlkpjnaffgihfjhdgjkdjg
     (Brave asks you to confirm with a real click.)
  2. Pair each profile:
       browse pair --wait-seconds 600
     then in that profile: Extensions -> browse -> Options -> advanced ->
     Pairing code -> enter the printed code -> Connect.
  3. Verify:
       browse status --json
       browse navigate https://example.com

Docs: https://opencode.ai/product/browse
EOF
