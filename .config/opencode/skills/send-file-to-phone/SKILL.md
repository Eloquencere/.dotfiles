---
name: Send File to Phone
description: Send files from this machine to the user's phone (Android/iOS) over Tailscale. Use when the user asks to send, share, push, or transfer a file/photo to their phone, or mentions Taildrop or "send it to my phone".
---

# Send File to Phone

Transfer files to the user's phone using **Taildrop** over Tailscale. Prefer
Taildrop; fall back to an HTTP server only if Taildrop fails.

## Workflow

1. **Check Tailscale is up and the phone is online.**

   ```sh
   tailscale status
   tailscale file cp --targets
   ```

   `--targets` lists peers that accept Taildrop as `IP<TAB>hostname`. If the
   phone is missing, it is offline, logged out, or has Taildrop disabled in
   the app — ask the user to open the Tailscale app on the phone.

2. **Confirm permission to preside over Tailscale.**

   `tailscale file cp` needs either root or `--operator` set for the current
   user. Run it directly first. If it fails with `Access denied: file access
   denied`, stop and ask the user to run:

   ```sh
   sudo tailscale set --operator="$USER"
   ```

   Never attempt to elevate on your own, and note that `--operator` is
   all-or-nothing (it is not scoped to file transfer). Do not set it without
   explicit approval.

3. **Send.** Use the helper script (handles target discovery and quoting):

   ```sh
   ~/.config/opencode/skills/send-file-to-phone/scripts/send-file.sh <file...> [--to <peer>]
   ```

   Or directly — always quote paths, they often contain spaces:

   ```sh
   tailscale file cp "path/to/file" <peer>:
   ```

   Pass multiple files in one call; they arrive as separate Taildrop items.

4. **Interpret the result.**

   - Exit code `0` = handed to the peer and queued, even if it printed
     `warning: <peer> is not replying; trying anyway`. Report success.
   - The command can take 10-30s while it retries; don't assume failure.
   - Tell the user where to look: Tailscale app → Files/Receive, or the
     phone's `Download/` folder. Android usually needs the user to accept.
   - If it hangs with "not replying" for long, the phone is asleep or the app
     is backgrounded; ask the user to open the Tailscale app and retry once.

5. **Verify and clean up.** Confirm file size matches the source
   (`stat -c %s`). Do not leave stray servers or temp files behind.

## Fallback: HTTP server (no Tailscale privileges needed)

Use when Taildrop is unavailable or the user does not want `--operator`.
Bind to the tailnet IP only so nothing is exposed to the LAN or internet:

```sh
IP=$(tailscale ip -4)
cd <dir> && nohup python3 -m http.server 8000 --bind "$IP" >/tmp/opencode/fileserver.log 2>&1 &
```

Then give the user `http://$IP:8000/` (or the URL-encoded file path) to open
on the phone. Check the port is free first, verify with `curl -o /dev/null -w
'%{http_code}'`, and stop the server (`pkill -f "http.server 8000"`) when the
user is done. Note: `pkill -f` can match your own shell — verify with `ss
-ltn` afterwards.

## Notes

- Do not use `sudo` for the transfer itself.
- Never expose the server on `0.0.0.0`; always bind the Tailscale IP.
- If the user says "done" after a transfer, stop any fallback server and
  remove its log.
