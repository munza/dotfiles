# OpenCode coding agent. Defaults turn web search on and, with the agents
# module, read skills from ~/.agents/skills only.
#
# Every file in config/opencode, shared or the host's (see config-links.nix),
# is linked to ~/.config/opencode/<same path>, so edits apply at once. Files are linked one
# by one, not the folder: OpenCode installs plugin dependencies (node_modules,
# package.json) next to them, and those stay out of the repo. Global rules come
# from ~/.claude/CLAUDE.md, which OpenCode reads when it has no AGENTS.md.
{ flake, inputs, ... }:
flake.lib.mkModule {
  name = "opencode";
  description = "the OpenCode coding agent";
  enable = false;

  glue =
    { config, pkgs, ... }:
    {
      # From llm-agents: prebuilt, updated with flake inputs.
      home.packages = [ inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode ];
      dotfiles.configLinks = map (f: "opencode/${f}") (config.lib.dotfiles.files "opencode");
    };

  defaults =
    { config, lib, ... }:
    {
      home.sessionVariables = {
        # Turns on the websearch tool (Exa); webfetch is on without it.
        OPENCODE_ENABLE_EXA = "1";
      }
      // lib.optionalAttrs config.dotfiles.agents.enable {
        # The agents module links the same skills into ~/.claude/skills and
        # ~/.agents/skills, so reading both would list each one twice (about
        # 1,500 tokens a request).
        OPENCODE_DISABLE_CLAUDE_CODE_SKILLS = "1";
      };
    };
}
