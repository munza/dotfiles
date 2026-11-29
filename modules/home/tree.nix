# tree: directory listings. Defaults make `tree` show dotfiles and skip .git.
{ flake, ... }:
flake.lib.mkModule {
  name = "tree";
  description = "tree";
  enable = false;

  glue = { pkgs, ... }: { home.packages = [ pkgs.tree ]; };

  defaults.home.shellAliases.tree = "tree -a -I .git";
}
