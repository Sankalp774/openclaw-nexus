# OpenClaw NEXUS

![openclaw-nexus project poster](docs/artwork/project-poster.png)

[![check](https://github.com/Sankalp774/openclaw-nexus/actions/workflows/check.yml/badge.svg)](https://github.com/Sankalp774/openclaw-nexus/actions/workflows/check.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![GitHub](https://img.shields.io/badge/github-Sankalp774%2Fopenclaw-nexus-181717?logo=github)](https://github.com/Sankalp774/openclaw-nexus)

> OpenClaw NEXUS is a homelab that turns an old phone, a tablet, and a MacBook into one local agent system: vision, dashboard, and skills on top of OpenClaw.

**Repo:** [github.com/Sankalp774/openclaw-nexus](https://github.com/Sankalp774/openclaw-nexus) · **Issues / roadmap:** [github.com/Sankalp774/openclaw-nexus/issues](https://github.com/Sankalp774/openclaw-nexus/issues)

This is **not another ChatGPT wrapper**. A retired Realme Narzo is the camera, a Pad Go is the kiosk, a MacBook Air M5 runs [OpenClaw](https://github.com/openclaw/openclaw) and a local 20B model, and a Vivobook can help with a second local model. You talk to it from the daily phone on WhatsApp. The daily phone is **control only** — it never becomes a camera node.

Built as an **extension of OpenClaw**, not a fork of the core. Upstream stays at [openclaw/openclaw](https://github.com/openclaw/openclaw) (Peter Steinberger / OpenClaw Foundation). This repo keeps *your* pieces: the Narzo vision skill, a Pad dashboard, capture scripts, and the network/safety docs.

![NEXUS architecture](diagrams/nexus-overview.png)

## Problem

Local multi-device agents usually collapse into one of two messes: a single laptop chat box, or a pile of undocumented IPs. NEXUS is the missing middle — leftover hardware, one skill that can *see*, a tablet you can leave on the desk, and a written rule that the phone in your pocket is not a sensor.

## Hardware

| Device | Role | Status |
|--------|------|--------|
| **MacBook Air (Apple M5)** | OpenClaw gateway + local `gpt-oss-20b` | working |
| **ASUS Vivobook** | Helper — LM Studio / Qwen 3.5 27B | working (LAN) |
| **Realme Narzo** | IP Webcam (`/shot.jpg`, `/video`) | working |
| **Pad Go** | Dashboard kiosk | in progress |
| **Google Home** | Voice in/out | planned |
| **Jio extender** | 5 GHz for video, 2.4 GHz for IoT | working |
| **Daily phone** | WhatsApp / Telegram only. **Not a node.** | working |

Details: [docs/hardware.md](docs/hardware.md) · [docs/architecture.md](docs/architecture.md) · [docs/network.md](docs/network.md)

## What works today vs planned

| Piece | Status |
|-------|--------|
| OpenClaw on the MacBook (official install) | working |
| Local text model (`omlx` / gpt-oss-20b) | working |
| WhatsApp + Telegram as control chats | working |
| `narzo-vision` skill (still → describe) | working (draft, Gemini CLI for vision) |
| Snapshot + 5-min loop scripts | working |
| Node camera APIs denied (daily phone) | working |
| Vivobook LM Studio helper | working |
| Pad dashboard (static HTML) | in progress (v1 in this repo) |
| Tailscale mesh | in progress (intended path; LAN works now) |
| Google Home voice | planned |
| Job-hunt flow on the same agent | planned |

## Quick start

You need OpenClaw already installed. This repo does not vendor it.

```bash
git clone https://github.com/Sankalp774/openclaw-nexus.git
cd openclaw-nexus
cp .env.example .env          # set NARZO_CAM_BASE
cp dashboard/config.example.js dashboard/config.js
chmod +x scripts/*.sh skills/narzo-vision/scripts/describe_image.py
```

1. **Tailscale** (off-LAN) or stay on the Jio LAN. `tailscale up` on MacBook, Narzo, Pad Go, Vivobook.
2. **IP Webcam** on the Narzo. Confirm `http://<narzo>:8080/shot.jpg` in a browser. Prefer **5 GHz**.
3. **OpenClaw** on the MacBook. Copy `skills/narzo-vision/` into `~/.openclaw/workspace/skills/`.
4. **Dashboard** on the Pad Go: open `dashboard/index.html` (or a tiny static server from the MacBook).

```bash
./scripts/status.sh
./scripts/snapshot.sh                 # captures/YYYY-MM-DD_HH-MM.jpg
./scripts/capture-loop.sh             # every 5 minutes
python3 skills/narzo-vision/scripts/describe_image.py
```

Ask the agent: *what's on the desk?* Demo script: [docs/demo.md](docs/demo.md). Safety: [docs/safety.md](docs/safety.md).

## Demo

Add an unlisted YouTube / GIF link here when you record the 60-second run.

Until then, UI-only screenshots (no room photos):

| Tailscale (redacted) | OpenClaw gateway | Pad dashboard |
|----------------------|------------------|---------------|
| ![Tailscale](assets/screenshots/tailscale-status.png) | ![OpenClaw](assets/screenshots/openclaw-gateway.png) | ![Dashboard](assets/screenshots/pad-dashboard.png) |

## Skills

| Skill | What it does |
|-------|----------------|
| [`narzo-vision`](skills/narzo-vision/SKILL.md) | Fetch IP Webcam `/shot.jpg`, save locally, describe the scene |

That skill is the original part of NEXUS. Swap Gemini for a local VLM when you have one; the fetch/save path stays.

## Stack

- [OpenClaw](https://github.com/openclaw/openclaw) gateway + workspace skills
- Local model via `omlx` (gpt-oss-20b); optional LM Studio on the Vivobook
- Tailscale overlay + Jio extender (LAN optional, faster for MJPEG)
- IP Webcam on Android
- Static HTML dashboard for the Pad

## Your role (if you are reading this as a hiring packet)

Integration, not a model-from-scratch claim:

1. Multi-device agent topology (brain / camera / kiosk / helper / control)
2. A new OpenClaw skill for phone-as-camera, with env-based URLs
3. A kiosk dashboard someone else can copy onto an old tablet
4. Network notes that actually match a small Indian home LAN (Jio extender, 5 vs 2.4 GHz)
5. Safety defaults: no daily-phone camera, local stills, no WAN port-forwards

## Copy the useful parts

| Want | Take |
|------|------|
| The vision skill | `skills/narzo-vision/` |
| Capture helpers | `scripts/` |
| Pad UI | `dashboard/` |
| How to wire devices | `docs/` |
| OpenClaw itself | [github.com/openclaw/openclaw](https://github.com/openclaw/openclaw) |

Do **not** copy: model weights, room photo archives, `.env`, WhatsApp sessions, Tailscale auth keys, or `~/.openclaw/openclaw.json`.

## Repo layout

```
openclaw-nexus/
├── README.md
├── LICENSE                 # MIT
├── Makefile                # make check | snapshot | status | dashboard
├── docs/                   # architecture, hardware, network, safety, demo
├── skills/narzo-vision/    # original skill
├── dashboard/              # Pad Go kiosk (static HTML)
├── scripts/                # snapshot, 5-min loop, status
├── diagrams/
└── assets/screenshots/     # UI only — no room photos
```

```bash
git clone git@github.com:Sankalp774/openclaw-nexus.git
cd openclaw-nexus
make check
make dashboard    # Pad UI at http://127.0.0.1:8765
```

Roadmap lives in [GitHub Issues](https://github.com/Sankalp774/openclaw-nexus/issues). How to contribute: [CONTRIBUTING.md](CONTRIBUTING.md). Changelog: [CHANGELOG.md](CHANGELOG.md).

## License

MIT for the files in *this* repo. OpenClaw has its own license — link it, don't vendor it unless you know you may.
