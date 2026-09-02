# Safety

A local agent with a camera is still a camera. These rules are part of
the design, not a footer.

## No main-phone camera

The daily phone is a **control surface**. OpenClaw node commands that
touch sensors on companion devices are denied:

- `camera.snap`
- `camera.clip`
- `screen.record`

Vision goes through Narzo + IP Webcam only. If that phone is off, the
agent cannot see. That is the correct failure mode.

## Local-only snapshots

- `captures/` and `snapshots/` are gitignored.
- Do not commit room photos, people, mail, whiteboards, or ID documents.
- Do not upload stills to a random cloud "for convenience."
- The public GitHub screenshots are **UI chrome only** (Tailscale
  redacted, gateway text, dashboard layout) — never a live desk.

If you publish a demo, film the Pad UI and the chat transcript, not the
raw JPEG.

## Heat and battery on Narzo

IP Webcam keeps the camera and radio awake. On a cheap phone that means:

- Keep it on a charger and a stand, not in a pocket or under a pillow.
- Dim the screen. 720p is enough. High FPS MJPEG is worse than stills.
- Feel the back after 30 minutes. If it is uncomfortably hot, drop
  resolution, switch to the 5-minute still loop, or stop.
- Do not leave a swollen battery unattended. Retired phones fail that way.

The 5-minute loop (`scripts/capture-loop.sh`) is gentler than a 24/7
`/video` stream on the Pad.

## Network

- No WAN port-forward of `:8080` or `:18789`.
- Prefer Tailscale over "just expose it, I'll remember to close it."
- IP Webcam password on, even on LAN.
- Gateway stays on loopback unless you know why it should not.

## People in frame

The desk camera will eventually see a guest, a family member, or you in
pyjamas. Defaults:

- Aim at a desk / work area, not a bed or a doorway to a shared room.
- The skill prompt says **do not guess identities**.
- Ask before leaving the camera running when someone else is in the room.
- Delete `captures/` when you are done debugging.

## Secrets that never belong in this repo

| Don't | Why |
|-------|-----|
| `openclaw.json`, WhatsApp session, Telegram bot token | Account takeover |
| Tailscale auth keys, live status with emails | Network takeover |
| `.env` with real IPs you care about keeping private | Recon |
| 20B / 27B weights | Huge, not yours to redistribute |
| Room JPEG archives | Privacy |

See `.gitignore`. If `git status` shows a `.jpg` from the room, stop.

## What this project is not

NEXUS is a single-operator homelab. It is not a baby monitor, not a
nanny cam, not a store CCTV, and not a product that watches people who
did not opt in.
