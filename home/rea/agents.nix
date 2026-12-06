{
  config,
  lib,
  pkgs,
  ...
}:

let
  read = path: lib.removeSuffix "\n" (builtins.readFile path);
  base = read ./agents/base.md;
  platformRouting =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "- macOS has Ego-Lite (`ego-browser`) for authorized logged-in profiles and Spaces. Use `cua-driver` when the desktop task needs its MCP interface."
    else if pkgs.stdenv.hostPlatform.isLinux then
      "- Linux has no Ego-Lite. Use Orca or the selected browser. On KDE Plasma Wayland, prefer targeted Portal / `cua-driver` for capabilities the accessibility tree lacks."
    else
      "- Use the selected browser and desktop provider available on this platform.";
  routing = read ./agents/desktop-routing.md + "\n" + platformRouting;
  instructions =
    name: profile:
    builtins.toFile name (
      lib.concatStringsSep "\n\n" [
        base
        (read profile)
        routing
      ]
      + "\n"
    );
  claudeImport = profile: "@${config.home.homeDirectory}/.${profile}/AGENTS.md";
  skill = ./agents/skills/desktop-browser-routing/SKILL.md;
in
{
  home.file = {
    ".claude/AGENTS.md".source = instructions "claude-AGENTS.md" ./agents/profiles/claude.md;
    ".claude/CLAUDE.md".source = builtins.toFile "claude-CLAUDE.md" (claudeImport "claude" + "\n");
    ".claude-2/AGENTS.md".source = instructions "claude-2-AGENTS.md" ./agents/profiles/claude-2.md;
    ".claude-2/CLAUDE.md".source = builtins.toFile "claude-2-CLAUDE.md" (
      claudeImport "claude-2" + "\n\n" + read ./agents/profiles/claude-2-claude.md + "\n"
    );
    ".codex/AGENTS.md".source = instructions "codex-AGENTS.md" ./agents/profiles/codex.md;
    ".gemini/GEMINI.md".source = instructions "gemini-GEMINI.md" ./agents/profiles/gemini.md;
    ".agents/skills/desktop-browser-routing/SKILL.md".source = skill;
    ".codex/skills/desktop-browser-routing/SKILL.md".source = skill;
  };
}
