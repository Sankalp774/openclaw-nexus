# Network

NEXUS uses a Jio Wi-Fi extender at home and [Tailscale](https://tailscale.com)
when devices are not on that LAN. Nothing in this repo is a public server.

## Home radio (Jio extender)

Two SSIDs (or one band-steering AP — then pin the video devices to 5 GHz
in their Wi-Fi settings):

| Band | Put these here | Why |
|------|----------------|-----|
| **5 GHz** | MacBook, Vivobook, Narzo, Pad Go | MJPEG and stills need airtime |
| **2.4 GHz** | Google Home, cheap IoT | Range, not throughput |

If the dashboard stutters, the first question is "is Narzo on 5 GHz?" not
"is Tailscale down?"

LAN IPs are fine at home and faster for `/video`. Do not put those IPs in
git. `.env` is the place.

## Tailscale

Install Tailscale on:

- MacBook (always)
- Narzo (Android)
- Pad Go (Android)
- Vivobook (Windows)
- optional: daily phone, for MagicDNS only

Then `tailscale up` on each. MagicDNS gives stable names like `narzo` so
`.env` does not need a `100.x` address.

**Do not commit auth keys, account emails, or a live `tailscale status`
with login names.** A redacted example:

```text
# tailscale status   (emails stripped)
100.x.x.x    macbook-air    tagged-device    macOS      active
100.x.x.x    narzo          tagged-device    android    active
100.x.x.x    pad-go         tagged-device    android    idle
100.x.x.x    vivobook       tagged-device    windows    -
```

Check from the MacBook:

```bash
./scripts/status.sh
```

If the CLI says Tailscale is stopped:

```bash
tailscale up
```

## What is exposed (and what is not)

| Service | Bind | Reachability |
|---------|------|----------------|
| OpenClaw gateway `:18789` | loopback on the MacBook | Local process + chat channels. Not WAN. |
| IP Webcam `:8080` | Narzo, all interfaces | LAN + Tailscale. **No router port-forward.** |
| LM Studio `:1234` | Vivobook | LAN / Tailscale. Not WAN. |
| Dashboard | static files | Opened on Pad Go; no backend. |

IP Webcam has a username/password option. Use it. It is not a substitute
for keeping port 8080 off the public internet.

## Off-LAN path

Operator is out, Narzo is still on the desk:

1. MacBook at home, OpenClaw up, Tailscale up.
2. Narzo Tailscale up, IP Webcam running.
3. `$NARZO_CAM_URL=http://narzo:8080/shot.jpg` resolves via MagicDNS.
4. Ask on WhatsApp: "what's on the desk?"
5. Skill fetches the still over Tailscale, describes, replies.

The Pad Go dashboard at a café would iframe `http://narzo:8080/video`
over Tailscale. Expect a few seconds of lag. Stills are more reliable
than live MJPEG off-LAN.

## CORS and the dashboard

Browsers treat IP Webcam as a foreign origin. The live `<img>` / iframe
works more often than `fetch()`. If **Snap** fails in the dashboard but
`./scripts/snapshot.sh` works, that is CORS, not a dead camera. Use the
script; the dashboard is a viewer.
