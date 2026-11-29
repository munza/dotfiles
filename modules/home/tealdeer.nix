# tealdeer: `tldr <command>` shows short, example-first help pages. Defaults
# download the pages and keep them up to date, so they work on a fresh Mac.
{ flake, ... }:
flake.lib.mkModule {
  name = "tealdeer";
  description = "tealdeer";
  glue.programs.tealdeer.enable = true;
  defaults.programs.tealdeer.settings.updates.auto_update = true;
}
