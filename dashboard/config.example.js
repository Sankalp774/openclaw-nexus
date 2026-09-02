// Copy to config.js (gitignored) or edit the defaults in app.js.
// Camera URLs are not secrets, but they are *your* LAN / tailnet — keep
// them out of git if you do not want them indexed.
window.NEXUS_CONFIG = {
  // IP Webcam base, no trailing slash.
  // Examples: "http://narzo:8080"  or  "http://100.x.x.x:8080"
  cameraBase: "http://narzo:8080",
  snapshotPath: "/shot.jpg",
  videoPath: "/video",
  // How often the dashboard refreshes the still if live MJPEG fails (ms).
  stillRefreshMs: 5000,
  loopMs: 300000,
};
