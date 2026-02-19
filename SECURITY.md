# Security

## Reporting

If you discover a security issue, please open a [private vulnerability report](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability) on GitHub, or file an issue with minimal details.

## Sensitive Areas

Nightcap requests:

- **Automation / Apple Events** access to System Events (for shutdown). The app is unsandboxed because this permission requires it.
- **Notifications** permission (fallback when overlay cannot be shown).

## Force Mode Warning

Force mode attempts to force-quit apps before shutdown. This can cause data loss if apps have unsaved work.
