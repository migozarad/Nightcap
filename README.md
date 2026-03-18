# Nightcap

Don't fight your willpower. Nightcap shuts down your Mac on schedule and ends your day on time.

Nightcap is a macOS menu bar app for recurring shutdown routines. You pick days and time, Nightcap starts a countdown, then attempts shutdown.

![Nightcap countdown overlay](assets/screenshot.png)

## Features

- Recurring shutdown schedule (days of week + time)
- Countdown overlay on all displays and Spaces
- Optional **Force mode** (force-quit apps before shutdown)
- Configurable countdown duration (1-30 minutes, default 5)
- Draggable overlay; double-click toggles between bottom and center
- Multi-monitor aware overlay reconfiguration
- Notification fallback when countdown begins while the screen is locked
- Automatic login-item registration at app startup
- Locale-aware time formatting (12/24-hour display)
- Localized string catalog (`Localizable.xcstrings`)
- No analytics or telemetry

## Download

Grab the latest DMG from [Releases](../../releases/latest). Open the DMG, drag Nightcap to Applications, done.

> **Note:** The app is signed but not yet notarized by Apple. On first launch macOS may show *"Apple could not verify…"*. To open it, **right-click the app → Open**, then click **Open** in the dialog. This is only needed once.

## Requirements

- macOS 26+ (Tahoe)
- Xcode 26+ (for building from source)

## Build And Run

1. Clone the repository.
2. Open `Nightcap.xcodeproj` in Xcode.
3. Run the `Nightcap` scheme.

Command line build:

```sh
xcodebuild -project Nightcap.xcodeproj -scheme Nightcap -configuration Debug -derivedDataPath build/DerivedData build CODE_SIGNING_ALLOWED=NO
```

## Build Configurations

- `Debug`: uses `MockShutdownBackend` and does **not** actually shut down your Mac.
- `Release`: uses `AppleScriptShutdownBackend` and performs real shutdown via System Events.

If you need to validate real shutdown behavior, test with a Release build on a non-critical machine/session.

## Permissions

Nightcap may request:

- Automation / Apple Events: to send shutdown commands to System Events
- Notifications: to show fallback notifications

The app runs unsandboxed because this Apple Events workflow requires it.

## Behavior Notes

- During countdown, the overlay shows on all active displays.
- If the machine is asleep at shutdown time, that shutdown is skipped.
- There is no catch-up shutdown for missed events.
- The overlay includes a **Shut down now** action for immediate shutdown.

## Force Mode

Force mode attempts to force-quit user apps before shutdown. This can improve shutdown determinism, but it may cause data loss in apps with unsaved work.

## Repository Layout

```text
Nightcap/
  App/          App entry and shared state
  UI/           Menu bar UI, settings window, overlay
  Services/     Scheduling, notifications, sleep/lock watch, shutdown backends
  Models/       Schedule and weekday models
  Resources/    Localization files
scripts/
  release.sh    Build, sign, notarize, and publish a release
```

## Releasing

To create a signed, notarized release DMG and upload it to GitHub:

```sh
./scripts/release.sh
```

This builds Release, signs with Developer ID, notarizes with Apple, staples the ticket, tags the commit, and uploads to GitHub Releases. Requires a Developer ID Application certificate and notarization credentials stored via `xcrun notarytool store-credentials`.

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for lifecycle and component details.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## Security

See [SECURITY.md](SECURITY.md).

## Code Of Conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## License

Licensed under [MIT](LICENSE).
