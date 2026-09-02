(() => {
  const $ = (id) => document.getElementById(id);
  const cfg = Object.assign(
    {
      cameraBase: "http://narzo:8080",
      snapshotPath: "/shot.jpg",
      videoPath: "/video",
      stillRefreshMs: 5000,
      loopMs: 300000,
    },
    window.NEXUS_CONFIG || {}
  );

  const shotUrl = () =>
    `${cfg.cameraBase.replace(/\/$/, "")}${cfg.snapshotPath}?t=${Date.now()}`;
  const videoUrl = () =>
    `${cfg.cameraBase.replace(/\/$/, "")}${cfg.videoPath}`;

  const logEl = $("log");
  const stage = $("stage");
  const thumbs = $("thumbs");
  const pillCam = $("pill-cam");
  const pillLoop = $("pill-loop");
  const stills = [];
  let loopTimer = null;
  let mode = "idle";

  function log(msg) {
    const stamp = new Date().toLocaleTimeString();
    logEl.textContent = `[${stamp}] ${msg}`;
  }

  function setCamPill(text, on) {
    pillCam.textContent = `camera: ${text}`;
    pillCam.classList.toggle("on", !!on);
  }

  function remember(url) {
    stills.unshift(url);
    if (stills.length > 4) stills.pop();
    thumbs.innerHTML = "";
    stills.forEach((src) => {
      const wrap = document.createElement("div");
      wrap.className = "thumb";
      const img = document.createElement("img");
      img.src = src;
      img.alt = "still";
      wrap.appendChild(img);
      thumbs.appendChild(wrap);
    });
    for (let i = stills.length; i < 4; i += 1) {
      const wrap = document.createElement("div");
      wrap.className = "thumb";
      wrap.textContent = "no still yet";
      thumbs.appendChild(wrap);
    }
  }

  function showPlaceholder(html) {
    stage.innerHTML = `<p class="placeholder">${html}</p>`;
  }

  function live() {
    mode = "live";
    stage.innerHTML = "";
    const frame = document.createElement("iframe");
    frame.title = "Narzo IP Webcam";
    frame.src = videoUrl();
    frame.referrerPolicy = "no-referrer";
    stage.appendChild(frame);
    setCamPill("live iframe", true);
    log(`iframe → ${videoUrl()}`);
  }

  function snap() {
    mode = "still";
    const url = shotUrl();
    stage.innerHTML = "";
    const img = document.createElement("img");
    img.alt = "Narzo still";
    img.src = url;
    img.onload = () => {
      setCamPill("still", true);
      log(`still ← ${url}`);
      remember(url);
    };
    img.onerror = () => {
      setCamPill("unreachable", false);
      showPlaceholder(
        `Could not load <code>${url}</code>.<br/>Check IP Webcam, 5 GHz Wi-Fi, Tailscale.<br/>Fallback: <code>./scripts/snapshot.sh</code>`
      );
      log(`still failed ← ${url}`);
    };
    stage.appendChild(img);
  }

  function describe() {
    const cmd = `python3 skills/narzo-vision/scripts/describe_image.py "${shotUrl().split("?")[0]}"`;
    $("cmd").textContent = cmd;
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(cmd).then(
        () => log("copied describe command — run it on the MacBook / OpenClaw"),
        () => log("run the skill on the MacBook (clipboard blocked)")
      );
    } else {
      log("run the skill on the MacBook (no clipboard API)");
    }
  }

  function toggleLoop() {
    if (loopTimer) {
      clearInterval(loopTimer);
      loopTimer = null;
      pillLoop.textContent = "loop: off";
      pillLoop.classList.remove("on");
      $("btn-loop").classList.remove("active");
      log("5-min loop off (this tab only; MacBook loop is scripts/capture-loop.sh)");
      return;
    }
    snap();
    loopTimer = setInterval(snap, cfg.loopMs);
    pillLoop.textContent = "loop: 5 min";
    pillLoop.classList.add("on");
    $("btn-loop").classList.add("active");
    log("5-min still refresh in this browser tab");
  }

  $("btn-live").addEventListener("click", live);
  $("btn-snap").addEventListener("click", snap);
  $("btn-describe").addEventListener("click", describe);
  $("btn-loop").addEventListener("click", toggleLoop);

  log(`cameraBase = ${cfg.cameraBase}  (edit dashboard/config.js)`);
})();
