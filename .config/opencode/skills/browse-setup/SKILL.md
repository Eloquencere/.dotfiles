---
name: Browse Setup
description: Install, pair, repair, or re-create OpenCode Browse (the real-browser MCP) on a new or existing machine; connect extra browser profiles; hide Chromium's "started debugging this browser" bar. Use when the user asks to set up browse on another machine, connect a browser/profile, fix missing browse tools, or stop the debugging banner.
---

# Browse Setup

Browse is a native MCP server plus a Chromium extension. The agent talks to
`browse mcp`; the extension drives the user's real browser through
`chrome.debugger`. Docs: <https://opencode.ai/product/browse>.

## What is machine-specific

| Item | Portable? | Notes |
| --- | --- | --- |
| `~/.config/opencode/opencode.jsonc` `mcp.servers.browse` | in dotfiles | Re-run install if the home path or username differs. |
| `~/.config/opencode/cli.json`, `themes/` | in dotfiles | Theme/settings travel with stow. |
| `~/.local/bin/browse` binary | no | Installed per machine by the installer. |
| Browser extension + pairing | no | Installed per browser profile; each profile pairs separately. |
| Brave desktop override (`--silent-debugger-extension-api`) | in dotfiles | At `.local/share/applications/`; regenerate if Brave path/version changes. |

The installer always places the binary in `~/.local/bin` (or `$XDG_BIN_HOME`)
and adds `.local/bin` to `PATH` when it had to copy it there, so the location is
reproducible.

## New machine

Prefer the helper script (Linux):

```sh
~/.config/opencode/skills/browse-setup/scripts/setup-browse.sh
```

Or do it by hand:

1. Install the binary and wire it into OpenCode:

   ```sh
   curl -fsSL https://opencode.ai/browse/install | bash -s -- --agent opencode
   ```

   This also rewrites the `mcp.servers.browse` entry with the correct absolute
   path and opens the Chrome Web Store for the first browser.

2. Reload and verify:

   ```sh
   opencode reload
   opencode mcp list          # expect: browse connected
   ```

3. Add the extension in every browser profile you want agents to use:
   <https://chromewebstore.google.com/detail/mfnicocicmmlkpjnaffgihfjhdgjkdjg>

   Brave requires a real click on **Add to Brave**; automation cannot accept
   the browser's install confirmation. Then pair that profile:

   ```sh
   browse pair --wait-seconds 600
   ```

   The code is valid for 10 minutes. In that profile: **Extensions → browse →
   Options → advanced → Pairing code**, enter the code, **Connect**. The
   command prints `✓ Paired ...` when it succeeds. Repeat per profile
   (e.g. Personal and Work); `browse pair --list` shows all paired browsers.

4. Verify end to end:

   ```sh
   browse status --json        # browsers + ids
   browse navigate https://example.com
   ```

   Browser ids look like `brave-dev-machine` and `brave-dev-machine-2`.
   Agents target a specific one with the `browser` option.

## Hide Chromium's debugging bar

Chromium shows **"<extension> started debugging this browser"** whenever an
extension attaches `chrome.debugger`. There is no browser or extension setting
for it; only a launch flag or an enterprise-policy install suppresses it.
Launch Brave with:

```sh
brave-browser-stable --silent-debugger-extension-api
```

On Linux this repo ships user-level desktop overrides in
`.local/share/applications/` (stowed to `~/.local/share/applications/`). They
add the flag to every Brave action. Regenerate them from the installed package:

```sh
mkdir -p ~/.local/share/applications
for f in brave-browser.desktop com.brave.Browser.desktop; do
  sed 's|^Exec=/usr/bin/brave-browser-stable|Exec=/usr/bin/brave-browser-stable --silent-debugger-extension-api|' \
    "/usr/share/applications/$f" > "$HOME/.local/share/applications/$f"
done
```

- The flag is **browser-wide**, so it covers every profile in that Brave process.
- It suppresses the warning for **every** debugger-capable extension, not just
  browse. Only enable it on a machine where all extensions are trusted.
- It only applies after a **full Brave quit and relaunch**, not a new window.
- The bar normally auto-closes ~5 s after browse detaches. While it is visible,
  its ✕/Cancel detaches browse from the tabs it controls.

## Troubleshooting

- `/usr/bin/browse` is often an `xdg-open` alias. `~/.local/bin` precedes it on
  PATH; the agent config uses the absolute path anyway.
- `browse status` reports relay, paired browsers, extension state and the next
  step. Logs: `~/.local/state/browse/logs/relay.log`.
- Tools missing in an open TUI: `opencode reload`, or restart the TUI.
- If a browser profile is installed but unpaired, `browse` cannot see it or its
  tabs. Pairing is the chicken-and-egg step that must be entered by hand.
- Uninstall everything with `browse uninstall` and remove the extension from
  each profile.

## macOS / Windows equivalents

```sh
curl -fsSL https://opencode.ai/browse/install | bash -s -- --agent opencode
irm https://opencode.ai/browse/install.ps1 | iex
```

On macOS/Windows the desktop override is unnecessary for the flag: edit the
Brave shortcut/LaunchAgent to append `--silent-debugger-extension-api`.
