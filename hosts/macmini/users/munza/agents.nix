# Agent rules (config/AGENTS.md) and skills, refreshed on every switch.
# herdr manages its own skills.
{
  dotfiles.agents.enable = true;

  dotfiles.agents.skills = {
    "vercel-labs/skills" = [ "find-skills" ];
    "vercel-labs/agent-skills" = [ "web-design-guidelines" ];
    "pbakaus/impeccable" = [ "impeccable" ];
    "mattpocock/skills" = [
      "diagnosing-bugs"
      "tdd"
      "codebase-design" # tdd's vocabulary
      "grilling"
      "prototype"
      "writing-for-agents"
      "wizard"
      "pr"
    ];
    "anthropics/skills" = [
      "webapp-testing"
      "mcp-builder"
      "skill-creator"
    ];
  };
}
