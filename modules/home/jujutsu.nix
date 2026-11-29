# Jujutsu (jj): a version control system that works on Git repos, with no
# staging area, automatic rebasing of descendants, and `jj undo` for any
# operation. Your name and email come from dotfiles.user. Defaults make bare
# `jj` show the log and diffs go through delta when the git module has it on.
{ flake, ... }:
flake.lib.mkModule {
  name = "jujutsu";
  description = "Jujutsu";
  enable = false;

  glue =
    { config, ... }:
    {
      programs.jujutsu = {
        enable = true;
        settings.user = {
          name = config.dotfiles.user.fullName;
          email = config.dotfiles.user.email;
        };
      };
    };

  defaults =
    { config, lib, ... }:
    {
      programs.jujutsu.settings = {
        ui.default-command = "log";
      }
      // lib.optionalAttrs config.programs.delta.enable {
        ui.pager = "delta";
        ui.diff-formatter = ":git";
      };
    };
}
