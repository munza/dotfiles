# ripgrep (rg): fast search that respects .gitignore. Defaults also search
# hidden files, skipping .git. Set through RIPGREP_CONFIG_PATH, so it applies
# to rg in the shell and in editors alike.
{ flake, ... }:
flake.lib.mkModule {
  name = "ripgrep";
  description = "ripgrep";
  glue.programs.ripgrep.enable = true;
  defaults.programs.ripgrep.arguments = [
    "--hidden"
    "--glob=!.git/"
  ];
}
