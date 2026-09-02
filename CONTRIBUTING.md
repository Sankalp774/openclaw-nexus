# Contributing

NEXUS is a single-operator homelab **around** [OpenClaw](https://github.com/openclaw/openclaw), not a fork of it. Useful PRs are skills, dashboard bits, scripts, and docs that help someone else wire an old phone + tablet + laptop the same way.

## Setup

```bash
git clone https://github.com/Sankalp774/openclaw-nexus.git
cd openclaw-nexus
cp .env.example .env
cp dashboard/config.example.js dashboard/config.js
```

You need your own OpenClaw install, IP Webcam, and (optional) Tailscale. This repo does not vendor OpenClaw or model weights.

## What belongs here

| Yes | No |
|-----|----|
| New skills under `skills/` | OpenClaw core source |
| Dashboard / scripts | `*.gguf`, `*.bin`, room JPEGs |
| Docs for hardware / network / safety | `.env`, tokens, WhatsApp sessions |
| Tests that do not need a live camera | Live Tailscale status with emails |

Daily phone stays **control only**. Do not add a skill that snaps the pocket-phone camera.

## Checks

```bash
make check
```

Same job as `.github/workflows/check.yml`.

## PR shape

One job per PR. Fill in `.github/PULL_REQUEST_TEMPLATE.md`. If the change is an OpenClaw gateway bug, open it upstream.
