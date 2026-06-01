# ScrollFix

Tiny macOS daemon that gives you natural scrolling on your trackpad and traditional scrolling on your mouse — independently. No Logitech app required.

## The problem

macOS has one scroll direction toggle that applies to both trackpad and mouse. If you use a third-party mouse (e.g. Logitech MX Master) alongside the built-in trackpad, you're forced to pick one behavior for both.

## How it works

ScrollFix installs a system-wide event tap. Every scroll event carries a `scrollPhase` field:

- **Trackpad** events always have a non-zero phase (Began / Changed / Ended) or a momentum phase (inertia after lifting your finger).
- **Mouse wheel** events have both phases at zero.

ScrollFix passes trackpad events through untouched and negates the delta fields on mouse wheel events, flipping their direction.

**System setting:** keep **Natural Scrolling ON** in System Preferences. ScrollFix handles the mouse reversal in userspace.

## Requirements

- macOS 13+
- Xcode Command Line Tools (`xcode-select --install`)
- Accessibility permission (prompted on first run)

## Build & run (one-off)

```bash
git clone <repo>
cd logi
swift build
.build/debug/ScrollFix
```

The first time you run it, macOS will ask for Accessibility permission. Grant it in **System Preferences → Privacy & Security → Accessibility**, then relaunch the binary.

## Install as a background daemon (auto-starts on login)

```bash
./install.sh
```

This builds a release binary, copies it to `/usr/local/bin/scroll-fix`, and registers a LaunchAgent so it starts automatically on every login. Logs are written to `/tmp/scrollfix.log`.

### Uninstall

```bash
launchctl unload ~/Library/LaunchAgents/com.szymonsadowski.scrollfix.plist
rm ~/Library/LaunchAgents/com.szymonsadowski.scrollfix.plist
rm /usr/local/bin/scroll-fix
```
