# Contributing

Thanks for improving Nightcap.

Please follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) in all project spaces.

## Development Setup

- macOS 26+ (Tahoe)
- Xcode 26+

Build locally:

```sh
xcodebuild -project Nightcap.xcodeproj -scheme Nightcap -configuration Debug -derivedDataPath build/DerivedData build CODE_SIGNING_ALLOWED=NO
```

## Important Build Behavior

- `Debug` builds use `MockShutdownBackend` and do not perform real shutdown.
- `Release` builds use the real AppleScript shutdown backend.

When validating real shutdown behavior, use Release and test safely.

## How To Contribute

1. Open an issue (bug, feature, or docs gap) before large changes.
2. Keep each PR focused on one concern.
3. Update docs and localization keys when user-visible behavior changes.
4. Include concise reproduction/verification steps in the PR description.

## Pull Request Checklist

- Code compiles successfully.
- Behavior changes are explained clearly.
- User-facing strings are localized in `Nightcap/Resources/Localizable.xcstrings`.
- README/SECURITY/CONTRIBUTING docs are updated if needed.
- No analytics, tracking, or telemetry added.

## Code Guidelines

- Prefer simple, explicit code over clever abstractions.
- Keep comments brief and only where logic is non-obvious.
- Avoid unnecessary dependencies.
- Preserve existing file layout and naming conventions.

## Testing Guidance

- Verify scheduling across at least one near-future shutdown time.
- Verify overlay behavior on multi-display setups when possible.
- Verify notification behavior when the screen is locked at countdown start.
- Verify Force mode changes carefully because force-quit can cause data loss.

## Project Layout

```text
Nightcap/
  App/          App entry and shared state
  UI/           Menu bar, settings, overlay
  Services/     Scheduling, sleep/lock watch, shutdown, notifications
  Models/       Schedule and weekday models
  Resources/    String catalog and assets
```
