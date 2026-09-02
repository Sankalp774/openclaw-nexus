# Hardware

Exact roles for this homelab. Buy nothing exotic — NEXUS is built from
devices that were already in the house.

| Device | Role | Notes | Status |
|--------|------|-------|--------|
| **MacBook Air (Apple M5)** | Brain. OpenClaw gateway, local `gpt-oss-20b`, skills, `captures/` | Stays plugged in when the loop runs. | working |
| **ASUS Vivobook** | Helper. LM Studio serving Qwen 3.5 27B on the LAN | Optional extra model; OpenClaw can point at its OpenAI-compatible port. | working |
| **Realme Narzo** | Vision node. IP Webcam app on port 8080 | Old phone on a stand, charger connected, screen dim. | working |
| **Pad Go** | Dashboard kiosk. Browser on `dashboard/index.html` | Landscape, stay-awake. Not a compute node. | in progress |
| **Google Home** | Voice in / voice out | Planned. Not wired yet. | planned |
| **Jio Wi-Fi extender** | Radio. 5 GHz for video + laptops, 2.4 GHz for Home | Place it so Narzo sees 5 GHz with line of sight if you can. | working |
| **Daily phone** | Control only. WhatsApp / Telegram to OpenClaw | **Not a node. Not a camera.** | working |

## Daily phone is control only

The phone in your pocket is how you *talk* to the agent. It is not how the
agent *looks*. OpenClaw companion node commands `camera.snap`, `camera.clip`,
and `screen.record` are denied so a skill cannot "just use the phone camera."

Reasons:

- The daily phone leaves the house. A homelab camera should not.
- Battery, heat, and notifications on the phone you actually use.
- Privacy: a pocket camera with an agent behind it is a different product
  than a retired Narzo aimed at a desk.

If you copy this setup, pick a **retired** phone for IP Webcam. Do not
install IP Webcam on the phone you carry.

## MacBook Air M5

- Runs OpenClaw (official install, not a fork).
- Local text model via `omlx` (`gpt-oss-20b-MXFP4-Q8`). Weights are local
  and **not** in this git repo.
- Gateway default: `http://127.0.0.1:18789`.
- Holds `~/.openclaw/workspace/skills/narzo-vision` (this repo's skill is
  the portable copy).

## Vivobook helper

LM Studio on the Vivobook exposes an OpenAI-compatible server (typically
port `1234`). OpenClaw can merge that provider for a larger/slower model.
This is optional. The MacBook 20B is enough for chat; the helper is for
headroom, not for vision.

Do not commit the LAN IP. Use a hostname in `.env`.

## Narzo + IP Webcam

Install [IP Webcam](https://play.google.com/store/apps/details?id=com.pas.webcam)
(the Alexander Ivanov app). Start the server, leave the app in the foreground
or use its background mode, and confirm:

```text
http://<narzo>:8080/shot.jpg     # still
http://<narzo>:8080/video        # MJPEG
```

Modest resolution (720p is plenty). High FPS MJPEG cooks the SoC and the
Wi-Fi. For the 5-minute loop you only need stills.

Mount it so the desk is in frame. Pointing it at a bed, a street, or a
shared room is a safety issue, not a feature — see [safety.md](safety.md).

## Pad Go

A cheap Android tablet is a better kiosk than a laptop lid. Open
`dashboard/index.html` (locally, or a tiny static server on the MacBook
over Tailscale). Full screen browser, stay awake, 5 GHz Wi-Fi.

The tablet does not run OpenClaw and does not store captures.

## Google Home

Planned as a voice satellite: "hey Google" is *not* the agent. A later
skill would speak answers through Home / Cast, or take a spoken trigger
and turn it into the same "what's on the desk?" path. Until that is
wired, voice is out of scope.

## Power

| Device | Power rule |
|--------|------------|
| MacBook | Charger when gateway + model are up |
| Narzo | Charger + stand; watch skin temperature |
| Pad Go | Charger if it is a 24/7 kiosk |
| Vivobook | On only when you want the helper model |
