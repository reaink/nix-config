## Desktop and Browser Routing

Prefer an interface over GUI clicks, and structured state over screenshots. Honor the user's selected tool and session within the privacy rules below.
Read the `desktop-browser-routing` skill before automating a logged-in browser, controlling a desktop GUI, or troubleshooting a route change.

1. Use the native CLI, API, MCP connector, or local files when they can complete the task.
2. Use a structured browser for web pages. Prefer the Orca embedded browser (`orca-cli`) for public and local pages. Follow the platform guidance for logged-in or concurrent sessions.
3. Use structured background control for desktop windows. Prefer `orca-computer-use`, or use `cua-driver` for cross-platform MCP or KDE Wayland Portal access.
4. Use a target-window screenshot and coordinates only for visual QA, a custom-drawn surface, or an action that the structured route cannot complete reliably.

### Privacy and authority

- Never access, read, or capture personal WeChat (`com.tencent.xinWeChat`, including Web WeChat), iMessage, WhatsApp, Telegram, Signal, 1Password, Bitwarden, Keychain Access, or Notification Center through any tool.
- Identify the exact app, window, tab, or page before acting. Prefer background input and notify the user before taking foreground focus, following the selected tool's approval requirements.
- Treat `unverified` as pending. Check the intended effect in the target before reporting success.
- Keep the same authorized target, account, and session on fallback. Obtain authorization before changing any of them or requesting broader permissions.
- Apply the existing authorization rules for external writes, including sends, payments, and publication.

### Platform
