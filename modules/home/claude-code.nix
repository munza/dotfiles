# Claude Code, from llm-agents (prebuilt, updated with flake inputs). Claude
# Code writes its own ~/.claude/settings.json, which stays yours: nothing is
# generated until programs.claude-code.settings is set from the host. Global
# rules and skills come from the agents module.
{ flake, inputs, ... }:
flake.lib.mkModule {
  name = "claude-code";
  description = "the Claude Code coding agent";
  enable = false;

  glue =
    { pkgs, ... }:
    {
      programs.claude-code = {
        enable = true;
        package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
      };
    };
}
