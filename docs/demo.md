# 60-second demo

Goal: a recruiter or OpenClaw user sees **one local agent, three leftover
devices**, not a ChatGPT wrapper.

Props: MacBook with OpenClaw up, Narzo running IP Webcam, Pad Go on the
dashboard, daily phone on WhatsApp. No live room close-ups on the recording
if you plan to post it — crop to the Pad UI + the chat.

## Script

**0:00–0:08 — the sentence**

> OpenClaw NEXUS is a homelab that turns an old phone, a tablet, and a
> MacBook into one local agent system: vision, dashboard, and skills on
> top of OpenClaw.

Show the architecture slide (`diagrams/nexus-overview.png`) or the desk
from far enough away that it is "a homelab," not "my bedroom."

**0:08–0:18 — devices**

Point, do not narrate a spec sheet:

- MacBook: OpenClaw + local 20B
- Narzo on a stand: the only camera
- Pad Go: dashboard
- Daily phone in your hand: chat, not a camera

**0:18–0:28 — Pad**

Pad Go shows `dashboard/index.html` with the live `/video` (or a still if
MJPEG is laggy). Hit **Snap**. A JPEG appears. Do not linger on private
papers on the desk.

**0:28–0:50 — the question**

On WhatsApp (or Telegram):

> what's on the desk?

Cut to the MacBook only if you must: the skill fetches `/shot.jpg`, then
a short description comes back on WhatsApp. Read one sentence of the
answer out loud. That is the product.

**0:50–0:60 — the point**

> This is not a fork of OpenClaw. The original part is the skill, the
> dashboard, and the network: Tailscale, a retired phone, a tablet kiosk.
> The daily phone never becomes a camera.

Optional last line if they ask "what's next":

> Voice on Google Home, a 5-minute capture loop that stays local, and a
> job-hunt flow on the same agent.

## Backup if the camera is down

Run this on the MacBook before you hit record:

```bash
./scripts/status.sh
```

If `/shot.jpg` fails, demo the dashboard chrome + the architecture + the
skill file. Do not fake a live description.

## What not to show

- `tailscale status` with your email
- `~/.openclaw/openclaw.json`
- A still that includes mail, IDs, other people, or a messy private room
- Model weight paths as if they were a flex (they are not in the repo)

## Recording notes

A phone video of the Pad + a screen recording of WhatsApp, side by side,
is enough. Drop the file on YouTube/unlisted or GitHub Releases and paste
the link at the top of the README under **Demo**. Until that exists, the
screenshots in `assets/screenshots/` carry the README.
