## Desktop and Browser Routing

- Prefer native CLI, API, MCP, or local files over GUI clicks, and structured state over screenshots.
- Read `desktop-browser-routing` before automating a logged-in browser, controlling a desktop GUI, or switching routes. Prefer Orca embedded browser (`orca-cli`) for public/local pages and `orca-computer-use` (or `cua-driver`) for background desktop control.
- **Privacy ban (strict):** Never access, read, or capture personal WeChat (`com.tencent.xinWeChat` / Web WeChat), iMessage, WhatsApp, Telegram, Signal, 1Password, Bitwarden, Keychain Access, or Notification Center through any tool.
- Identify the exact app/window/tab before acting, notify before taking foreground focus, verify the intended effect (treat `unverified` as pending), and keep the same authorized target/account/session on fallback.

### Platform