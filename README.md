# Nightcap

**Don't fight your willpower. Nightcap shuts down your Mac on schedule and ends your day on time.**

Nightcap is a macOS menu bar app that enforces a bedtime boundary by shutting down your Mac on a recurring schedule. No snooze, no skip, no dismiss — just a countdown and a shutdown.

![Nightcap countdown overlay](assets/screenshot.png)

## Features

- **Recurring shutdown schedule** — pick your days of the week and a shutdown time
- **Countdown overlay** — a large, unmissable countdown appears on all displays and all Spaces before shutdown
- **Force mode** — optionally force-quit apps before shutdown for a more deterministic shutdown
- **Configurable countdown duration** — 1 to 30 minutes (default: 5)
- **Draggable overlay** — drag the countdown overlay to reposition it; double-click to toggle between bottom and center
- **Multi-monitor support** — overlay appears on every connected display and adapts to display changes
- **Locked screen fallback** — sends a notification if the overlay cannot be shown on a locked screen
- **Launch at login** — registers as a login item automatically
- **Locale-aware time** — respects 12/24-hour system setting
- **Localization-ready** — all UI strings use `Localizable.xcstrings`
- **No analytics, no telemetry, no local logs**

## Requirements

- **macOS Tahoe** (macOS 26) or later
- Xcode 26 or later (to build from source)

## Build & Run

1. Clone the repo.
2. Open `Nightcap.xcodeproj` in Xcode.
3. Select the **Nightcap** scheme and hit **Run** (or `Cmd+R`).

Or from the command line:

```sh
xcodebuild -scheme Nightcap -configuration Debug build
```

## Permissions

Nightcap may request:

- **Automation / Apple Events** — to send a shutdown command to System Events
- **Notifications** — fallback for when the screen is locked and the overlay cannot appear

The app runs unsandboxed because Apple Events to System Events require it.

## How It Works

1. Set your shutdown schedule (days + time) in the settings window.
2. When the countdown starts, a floating overlay appears on all screens showing the remaining time.
3. The only action available is **Shut down now** (triggers immediate shutdown).
4. When the countdown reaches zero, Nightcap attempts to shut down your Mac.

If the Mac is **asleep** or Nightcap is **not running** at the scheduled time, the shutdown is skipped for that day. There is no catch-up shutdown.

## Force Mode

When **Force mode** is enabled, Nightcap will attempt to force-quit running apps before initiating shutdown. This makes shutdown more reliable but **may cause data loss** in apps with unsaved work.

With Force mode off, the system may block shutdown if any app presents an unsaved-changes dialog.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## Security

See [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
