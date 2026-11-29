# bat: cat with syntax highlighting and git changes in the margin. Defaults
# follow macOS's light or dark mode; pick the two themes in your host with
# programs.bat.config.theme-dark and theme-light.
{ flake, ... }:
flake.lib.mkModule {
  name = "bat";
  description = "bat";
  glue.programs.bat.enable = true;
  defaults.programs.bat.config.theme = "auto:system";
}
