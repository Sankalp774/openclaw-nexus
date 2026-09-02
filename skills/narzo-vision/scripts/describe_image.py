#!/usr/bin/env python3
"""Download an IP Webcam still and describe it.

Usage:
  describe_image.py                         # uses $NARZO_CAM_URL
  describe_image.py http://host:8080/shot.jpg
  describe_image.py --save captures/now.jpg

The local OpenClaw model on this homelab is text-only (gpt-oss-20b).
Vision is delegated to the `gemini` CLI when it is on PATH. If Gemini
is missing, the script still downloads the still and prints the path.
"""

from __future__ import annotations

import argparse
import os
import ssl
import subprocess
import sys
import tempfile
from datetime import datetime
from urllib.parse import urlparse
from urllib.request import Request, urlopen


DEFAULT_PROMPT = (
    "Describe the scene in this image concisely. Mention people, objects, "
    "text that is readable, and any notable change versus a tidy desk. "
    "Do not guess identities. If the image is dark or blocked, say so."
)


def env_url() -> str | None:
    return os.environ.get("NARZO_CAM_URL") or (
        f"{os.environ['NARZO_CAM_BASE'].rstrip('/')}/shot.jpg"
        if os.environ.get("NARZO_CAM_BASE")
        else None
    )


def download(url: str, dest: str) -> None:
    parsed = urlparse(url)
    if parsed.scheme not in ("http", "https") or not parsed.netloc:
        raise SystemExit(f"invalid URL: {url}")

    ctx = ssl.create_default_context()
    if os.environ.get("NARZO_INSECURE_TLS", "1") == "1":
        ctx.check_hostname = False
        ctx.verify_mode = ssl.CERT_NONE

    req = Request(url, headers={"User-Agent": "openclaw-nexus/narzo-vision"})
    with urlopen(req, timeout=20, context=ctx) as resp, open(dest, "wb") as out:
        out.write(resp.read())
    if os.path.getsize(dest) < 32:
        raise SystemExit(f"downloaded file is empty: {url}")


def describe_with_gemini(image_path: str, model: str, prompt: str) -> str:
    cmd = ["gemini", "--model", model, "--image", image_path, prompt]
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, check=True)
    except FileNotFoundError as exc:
        raise RuntimeError(
            "gemini CLI not on PATH. Install it, or use --save and describe later."
        ) from exc
    except subprocess.CalledProcessError as exc:
        err = (exc.stderr or exc.stdout or str(exc)).strip()
        raise RuntimeError(f"gemini failed: {err}") from exc
    return result.stdout.strip()


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Snapshot + describe Narzo IP Webcam")
    parser.add_argument("url", nargs="?", help="still URL (default: $NARZO_CAM_URL)")
    parser.add_argument("--save", metavar="PATH", help="keep a copy of the still")
    parser.add_argument(
        "--model",
        default=os.environ.get("GEMINI_VISION_MODEL", "gemini-pro-vision"),
        help="gemini model id",
    )
    parser.add_argument("--prompt", default=DEFAULT_PROMPT)
    parser.add_argument(
        "--download-only",
        action="store_true",
        help="skip Gemini; just fetch the still",
    )
    args = parser.parse_args(argv)

    url = args.url or env_url()
    if not url:
        print("Usage: describe_image.py <image-url>", file=sys.stderr)
        print("Or set NARZO_CAM_URL / NARZO_CAM_BASE", file=sys.stderr)
        return 2

    save_path = args.save
    tmp_dir = None
    if save_path:
        parent = os.path.dirname(os.path.abspath(save_path))
        if parent:
            os.makedirs(parent, exist_ok=True)
        dest = save_path
    elif args.download_only:
        os.makedirs("captures", exist_ok=True)
        dest = os.path.join(
            "captures", datetime.now().strftime("%Y-%m-%d_%H-%M") + ".jpg"
        )
    else:
        tmp_dir = tempfile.TemporaryDirectory()
        dest = os.path.join(tmp_dir.name, "snapshot.jpg")

    try:
        download(url, dest)
        if args.download_only:
            print(dest)
            return 0

        try:
            print(describe_with_gemini(dest, args.model, args.prompt))
        except RuntimeError as exc:
            print(str(exc), file=sys.stderr)
            stamp = datetime.now().strftime("%Y-%m-%d_%H-%M")
            fallback = args.save or f"captures/{stamp}.jpg"
            if not args.save:
                os.makedirs("captures", exist_ok=True)
                os.replace(dest, fallback)
                dest = fallback
                tmp_dir = None
            print(f"saved still: {dest}", file=sys.stderr)
            return 1
        return 0
    finally:
        if tmp_dir is not None:
            tmp_dir.cleanup()


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
