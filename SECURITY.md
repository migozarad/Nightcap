# Security Policy

## Supported Versions

Security fixes are provided for the latest code on the default branch.

| Version | Supported |
| --- | --- |
| Latest default branch | Yes |
| Older snapshots/releases | Best effort |

## Reporting A Vulnerability

Please use GitHub private vulnerability reporting:

- [Private vulnerability report](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability)

If private reporting is unavailable, open a minimal public issue without exploit details and ask maintainers for a private channel.

Include:

- Affected commit/tag/version
- Impact summary
- Reproduction steps or proof of concept
- Suggested mitigation (if known)

## Response Expectations

- Initial acknowledgement target: within 7 days
- Status updates: as fixes are triaged
- Coordinated disclosure preferred after a fix or mitigation is available

## Sensitive Areas

Nightcap uses:

- Automation / Apple Events access to System Events for shutdown commands
- Notifications for user-visible fallback messaging

Because of Apple Events requirements, the app is unsandboxed.

## Safety Note On Force Mode

Force mode can terminate apps with unsaved work. This is expected behavior and should be treated as a data-loss risk during use and testing.
