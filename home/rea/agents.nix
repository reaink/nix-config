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
  claudeInstructions = instructions "claude-AGENTS.md" ./agents/profiles/claude.md;
  claudeImport = builtins.toFile "claude-CLAUDE.md" "@${config.home.homeDirectory}/.claude/AGENTS.md\n";
  orchestrationPlaybook = ./agents/orchestration-playbook.md;
  sharedSkillsLink = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/skills";
  codexSkillLink = name: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/skills/${name}";
  desktopSkill = ./agents/skills/desktop-browser-routing/SKILL.md;
  reportSkill = ./agents/skills/report/SKILL.md;
  plainLanguageSkill = ./agents/skills/plain-language/SKILL.md;
  uiDesignSkill = ./agents/skills/ui-design/SKILL.md;
in
{
  home.file = {
    ".claude/AGENTS.md".source = claudeInstructions;
    ".claude/CLAUDE.md".source = claudeImport;
    ".claude/orchestration-playbook.md".source = orchestrationPlaybook;
    ".claude/skills".source = sharedSkillsLink;

    ".claude-2/AGENTS.md".source = claudeInstructions;
    ".claude-2/CLAUDE.md".source = claudeImport;
    ".claude-2/orchestration-playbook.md".source = orchestrationPlaybook;
    ".claude-2/skills".source = sharedSkillsLink;

    ".codex/AGENTS.md".source = instructions "codex-AGENTS.md" ./agents/profiles/codex.md;
    ".gemini/GEMINI.md".source = instructions "gemini-GEMINI.md" ./agents/profiles/gemini.md;

    ".agents/skills/desktop-browser-routing/SKILL.md".source = desktopSkill;
    ".agents/skills/report/SKILL.md".source = reportSkill;
    ".agents/skills/plain-language/SKILL.md".source = plainLanguageSkill;
    ".agents/skills/ui-design/SKILL.md".source = uiDesignSkill;

    ".codex/skills/desktop-browser-routing".source = codexSkillLink "desktop-browser-routing";
    ".codex/skills/report".source = codexSkillLink "report";
    ".codex/skills/plain-language".source = codexSkillLink "plain-language";
    ".codex/skills/ui-design".source = codexSkillLink "ui-design";

    ".local/bin/skills-sync" = {
      source = ./agents/bin/skills-sync;
      executable = true;
    };
    ".agents/vendor/pstack-enabled.txt".source = ./agents/pstack-enabled.txt;
    ".agents/vendor/public-skills.txt".source = ./agents/public-skills.txt;
  };
}
