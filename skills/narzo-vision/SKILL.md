---
name: narzo-vision
description: >
  Take a still from IP Webcam running on a Realme Narzo phone, save it locally,
  and describe the scene. Used when the operator asks what the camera sees
  (desk, room, object in frame) without using the daily phone's camera.
metadata:
  openclaw:
    emoji: "📸"
    requires:
      bins: ["python3", "curl"]
      env:
        - NARZO_CAM_URL
        - NARZO_CAM_BASE
      optional_bins: ["gemini"]
---

# Narzo Vision

Original NEXUS skill. OpenClaw on the MacBook does **not** get a camera of its
own. The retired Narzo is the only vision node. The daily phone is control-only.

IP Webcam (Android) endpoints this skill expects:

| Path | What |
|------|------|
| `/shot.jpg` | single JPEG still |
| `/video` | MJPEG stream (dashboard iframe) |
| `/` | IP Webcam's own web UI |

Base URL comes from the environment, never from a committed secret:

```bash
# .env  (gitignored)
NARZO_CAM_BASE=http://narzo:8080
NARZO_CAM_URL=http://narzo:8080/shot.jpg
```

Use a Tailscale MagicDNS name or a `100.x` address off-LAN. LAN IPs work on
the same Wi-Fi. Do not port-forward 8080 to the public internet.

## When to use

- Operator asks "what's on the desk?" / "what does Narzo see?"
- A capture-loop still needs a description
- Dashboard **Describe** is pressed (run this skill, then return the text)

Do **not** use this skill to photograph people without consent, to watch a
room continuously for anyone other than the operator, or to pull frames from
the daily phone.

## Quick start

```bash
# still + description (needs gemini CLI on PATH)
python3 skills/narzo-vision/scripts/describe_image.py

# still only, keep the file
python3 skills/narzo-vision/scripts/describe_image.py --download-only \
  --save "captures/$(date +%Y-%m-%d_%H-%M).jpg"

# or the bash helper
./scripts/snapshot.sh
```

## How it works

1. Fetch `$NARZO_CAM_URL` (default `http://<host>:8080/shot.jpg`).
2. Write JPEG under `captures/` (gitignored) or a temp file.
3. If `gemini` is installed, send the still with a short scene prompt.
4. Return the description to the OpenClaw session (WhatsApp / Telegram / web).

The homelab's primary local model (`omlx/gpt-oss-20b`) is **text-only**.
Vision is a deliberate side path: Gemini CLI when available, otherwise save
the still and say so. Swap the describer in `scripts/describe_image.py` if
you add a local vision model later.

## Safety rails

- Snapshots stay on the MacBook. Do not commit `captures/` or room photos.
- Node commands `camera.snap` / `camera.clip` stay denied in OpenClaw config
  so companion apps cannot use the daily phone camera.
- Narzo gets warm. Keep it charged, on a stand, screen dim, resolution modest
  if the loop is going to run for hours. See [docs/safety.md](../../docs/safety.md).

## Customization

- **URL**: `$NARZO_CAM_URL` or the first CLI argument.
- **Model**: `$GEMINI_VISION_MODEL` or `--model`.
- **Prompt**: `--prompt` or the `DEFAULT_PROMPT` string in the script.
- **TLS**: IP Webcam often speaks plain HTTP. If you enable HTTPS, the script
  accepts `$NARZO_INSECURE_TLS=1` for the self-signed cert.

## Errors worth returning to the operator

- Camera unreachable → "Narzo IP Webcam is down. Is the app in the foreground, and is Tailscale up?"
- Empty JPEG → "shot.jpg was empty; IP Webcam may be starting."
- Gemini missing → save the still, tell the operator the path, do not fake a description.
