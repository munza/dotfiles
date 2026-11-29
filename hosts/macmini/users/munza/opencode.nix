# OpenCode, set up lean by config/opencode: short build/plan prompts, short
# tool descriptions (plugins/terse-tools.js) and no separate glob/grep tools
# (the agent uses rg). Measured as "realistic V6" in ~/Code/opencode-evals:
# same tasks passed as stock OpenCode with about 3,200 instead of 4,900 tokens
# of fixed overhead per request.
{
  dotfiles.opencode.enable = true;
}
