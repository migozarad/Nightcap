# Architecture

## High-Level Overview

Nightcap is a menu bar app with one shared observable state object (`AppState`) that coordinates:

- schedule calculation
- countdown lifecycle
- overlay visibility/interaction
- shutdown execution
- sleep/lock signal handling

## Main Components

- `Nightcap/App/NightcapApp.swift`
  - app entry point
  - creates `AppState`
  - hosts `MenuBarExtra`
- `Nightcap/App/AppState.swift`
  - source of truth for configuration and runtime state
  - wires services at startup
- `Nightcap/Services/ScheduleService.swift`
  - computes next shutdown date
  - manages schedule timer and 1-second countdown timer
  - triggers overlay and shutdown
- `Nightcap/Services/SleepWatcher.swift`
  - listens for sleep/wake and lock/unlock notifications
  - updates `AppState` flags
- `Nightcap/UI/Overlay/OverlayController.swift`
  - creates one overlay window per screen
  - handles drag and double-click position toggle
  - animates window movement
- `Nightcap/Services/Shutdown/*`
  - backend abstraction for shutdown execution
  - `AppleScriptShutdownBackend`: real shutdown
  - `MockShutdownBackend` (`Debug` only): sends notification instead of real shutdown

## Runtime Flow

1. App launch creates `AppState` and calls `start()`.
2. Services are initialized and `ScheduleService.reschedule()` computes the next event.
3. At countdown start, overlay windows appear and countdown begins.
4. On countdown end:
  - if asleep: shutdown skipped, user notified, reschedule
  - otherwise: shutdown backend called, then reschedule

## Configuration And Persistence

- User settings are stored as JSON in `UserDefaults` (`ScheduleConfig`).
- `ScheduleConfig` fields:
  - schedule enablement
  - selected weekdays
  - shutdown time (`HH:mm`)
  - force mode
  - countdown minutes

## Build Mode Behavior

- `Debug`: `MockShutdownBackend` (safe for local dev)
- `Release`: `AppleScriptShutdownBackend` (real shutdown)

## Notifications

Notification service currently sends:

- shutdown imminent (when countdown begins while screen is locked)
- shutdown failed
- shutdown skipped due to sleep

## Design Constraints

- No external package dependencies
- Uses Apple Events for shutdown, so app is unsandboxed
- No catch-up shutdown for missed/offline events
