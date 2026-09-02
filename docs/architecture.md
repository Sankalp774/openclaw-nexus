# Architecture

OpenClaw NEXUS is a **homelab around OpenClaw**, not a fork of
[openclaw/openclaw](https://github.com/openclaw/openclaw). The MacBook runs
the official gateway and a local text model. Everything else is a node:
camera, dashboard, helper GPU/CPU, voice, control chat.

```
                    ┌─────────────────────────────────┐
                    │  MacBook Air M5                 │
                    │  OpenClaw gateway :18789        │
                    │  omlx / gpt-oss-20b (text)      │
                    │  skills/narzo-vision            │
                    └──────────────┬──────────────────┘
                                   │
              Tailscale overlay (off-LAN)  ·  LAN optional (faster MJPEG)
                                   │
        ┌──────────────┬───────────┼────────────┬────────────────┐
        │              │           │            │                │
        ▼              ▼           ▼            ▼                ▼
 ┌────────────┐ ┌────────────┐ ┌─────────┐ ┌──────────┐  ┌──────────────┐
 │ Narzo      │ │ Pad Go     │ │ Vivobook│ │ Google   │  │ Daily phone  │
 │ IP Webcam  │ │ dashboard  │ │ LM Studio│ │ Home     │  │ WhatsApp /   │
 │ :8080      │ │ kiosk      │ │ Qwen 27B │ │ voice    │  │ Telegram     │
 │ working    │ │ in progress│ │ working  │ │ planned  │  │ CONTROL ONLY │
 └────────────┘ └────────────┘ └─────────┘ └──────────┘  └──────────────┘

 Wi-Fi: Jio extender — 5 GHz for video + laptops, 2.4 GHz for Home / IoT
```

A rendered version lives in [`diagrams/nexus-overview.png`](../diagrams/nexus-overview.png).

## Trust boundary

| Layer | Trust | Notes |
|-------|-------|--------|
| MacBook OpenClaw | trusted | Operator's machine. Gateway bound to loopback by default. |
| Local 20B | trusted | Weights stay on disk; not in this repo. |
| Vivobook LM Studio | trusted LAN | Optional extra model. Same operator. |
| Narzo IP Webcam | trusted device, untrusted WAN | Still/MJPEG only. No WAN port-forward. |
| Pad Go browser | trusted device | Static dashboard, no secrets in JS. |
| WhatsApp / Telegram | operator's own chats | Allowlist DMs. No group exfil. |
| Daily phone | control surface | Camera APIs denied in OpenClaw node policy. |

OpenClaw already documents "trusted gateway, untrusted execution." NEXUS
adds a hardware rule on top: **the phone you carry is not a sensor.**

## Data flow: "what's on the desk?"

1. Operator types the question in WhatsApp (daily phone) or in the OpenClaw
   control UI (MacBook / Pad).
2. OpenClaw matches the `narzo-vision` skill.
3. Skill GETs `$NARZO_CAM_URL` (`/shot.jpg`).
4. JPEG lands in `captures/` on the MacBook (gitignored).
5. A vision model (Gemini CLI today; local VLM later) returns a short scene
   description.
6. The answer is sent back on the same channel. Pad Go can show the still
   in the dashboard iframe.

The 5-minute loop (`scripts/capture-loop.sh`) is the same fetch without the
question. It does **not** upload anywhere.

## 5 GHz vs 2.4 GHz

IP Webcam MJPEG is chubby. Put Narzo, the MacBook, Pad Go, and Vivobook on
the **5 GHz** SSID from the Jio extender. Leave Google Home and cheap IoT
on **2.4 GHz**. Mixing a live `/video` stream onto a busy 2.4 GHz radio is
the usual reason the dashboard looks like a slideshow.

Tailscale does not replace this: it encrypts and reaches off-LAN, but the
first hop is still that Wi-Fi. On the same LAN, prefer the LAN IP for the
iframe; use MagicDNS when you are not home.

## LAN is optional

| Situation | Path |
|-----------|------|
| All devices at home | LAN IPs, Tailscale idle or up |
| Operator away, Narzo still at home | Tailscale `100.x` / MagicDNS to `:8080` and to the gateway if you expose it |
| Gateway stays loopback | Dashboard and chats that need the agent still go through the MacBook process; do not bind the gateway to `0.0.0.0` without Tailscale Serve / auth |

Current OpenClaw config on this homelab keeps the gateway on **loopback**.
That is deliberate. Remote control is chat (WhatsApp/Telegram), not an open
Control UI on the internet.

## What is not in this repo

- OpenClaw source (link upstream instead)
- Model weights (`*.gguf`, `*.bin`)
- `~/.openclaw/openclaw.json` and channel tokens
- `captures/` stills of the actual room
