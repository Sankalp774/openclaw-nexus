# Security

This repo is a homelab **extension** of OpenClaw. It should never contain:

- `openclaw.json`, gateway tokens, WhatsApp sessions, Telegram bot tokens
- Tailscale auth keys or a live `tailscale status` with emails
- `.env` with real hosts you want private
- Model weights (`*.gguf`, `*.bin`)
- Room / desk / people JPEGs

`.gitignore` already blocks the usual paths. If a secret lands in git history, rotate it; do not just delete the file on `main`.

IP Webcam and the OpenClaw gateway stay off the public internet. Use Tailscale, not a router port-forward. The daily phone is control-only — see [docs/safety.md](docs/safety.md).
