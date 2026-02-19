# Contributing

Thanks for helping improve Nightcap.

## Prerequisites

- macOS Tahoe (macOS 26) or later
- Xcode 26 or later (latest stable)
- Swift + SwiftUI

## Building

Open `Nightcap.xcodeproj` in Xcode and run the **Nightcap** scheme, or build from the command line:

```sh
xcodebuild -scheme Nightcap -configuration Debug build
```

## Pull Requests

1. Keep changes focused — one concern per PR.
2. Follow the existing project structure and code style.
3. No analytics or telemetry additions.
4. Any change affecting shutdown behavior must include a clear rationale.

## Code Style

- Prefer clarity over cleverness.
- Comment only where behavior is non-obvious.
- No third-party dependencies.

## Project Structure

```
Nightcap/
  App/          — App entry point and shared state
  UI/           — Menu bar, settings window, overlay
  Services/     — Scheduling, sleep detection, shutdown, notifications
  Models/       — Data models (ScheduleConfig, Weekday)
  Resources/    — Localizable.xcstrings
```
