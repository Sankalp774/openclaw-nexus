# Scripts

All three read `.env` if it exists. Copy `.env.example` first. Never commit `.env`.

| Script | What |
|--------|------|
| `snapshot.sh` | GET `$NARZO_CAM_URL` → `captures/YYYY-MM-DD_HH-MM.jpg` |
| `capture-loop.sh` | `snapshot.sh` every `$CAPTURE_INTERVAL_SEC` (default 300) |
| `status.sh` | Tailscale (if installed), camera still, OpenClaw gateway, capture count |

```bash
chmod +x scripts/*.sh
./scripts/status.sh
./scripts/snapshot.sh
```

`captures/` is gitignored.
