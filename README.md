# Honkers Railway Launcher (patched)

Linux AppImage builds of [The Honkers Railway Launcher](https://github.com/an-anime-team/the-honkers-railway-launcher) with a few fixes.

## What's fixed

- **Repair** now actually reads `DownloadBlacklist.json`, so mission assets you removed in-game don't come back after a repair. Failures show an error toast and the repair screen always resets cleanly instead of hanging or crashing.
- **Classic background video** loops seamlessly from a cached 1080p30 H.264 copy with hardware decoding (falling back to the original WebM), and pauses when minimized or hidden or during repairs, updates, downloads, and gameplay.
- **Launch settings** now use a Heroic-style layout: a **Wrapper command** table (wrapper executable plus arguments, with add/edit/remove), **Environment variables** with add/edit/duplicate/remove, bulk edit and clear-all, and a **Game arguments** field appended to the launch command. Legacy simple commands such as `gamemoderun` migrate to the wrapper table automatically, while `%command%` and `%launch_args%` still work for custom commands. Wrappers stay active for the whole game session instead of exiting when jadeite hands off to `StarRail.exe` (so `game-performance`, `taskmod`, GameMode and similar tools work), and a literal `%command%` token in wrapper arguments is supported too.
- **No Sleep** keeps the system from suspending or locking the screen while the game is running, using the XDG desktop portal with a systemd-logind fallback.
- **Enhancement switches** (Gamemode, Gamescope, Wine Wayland, Sandbox) can be turned off even if the tool isn't currently installed, with sensitivity updating immediately.
- **Icons** now resolve both the app icon and the bundled action icons.
- **Performance**: background asset verification streams file hashes, the background metadata request is fetched once, first-time H.264 cache conversion uses a faster preset, repair progress updates are throttled, and launching reuses the already loaded config.

## Download

Grab the AppImage from [Releases](../../releases/latest). The hash is in `SHA256SUMS`.

## Notes

- Uses your system GTK4 and libadwaita.
- Bundles the GStreamer plugins and `gst-launch-1.0` needed for background video plus the WebP loader, so they don't have to be installed system-wide.
- Config stays in `~/.local/share/honkers-railway-launcher/`, same as the original launcher.
- Rebuilt automatically when upstream releases a new version. If a patch stops applying, the build fails instead of shipping something broken.
