# Entry point for a darwin host: `imports = [ inputs.dotfiles.darwinModules.default ];`
{ flake, ... }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  hmUsers = builtins.attrNames config.home-manager.users;
in
{
  # Through flake.darwinModules so modules needing this flake's inputs get them,
  # not the inputs of the flake importing this one.
  imports = [
    flake.modules.common.home
    flake.darwinModules.homebrew
    flake.darwinModules.nix
    flake.darwinModules.system
  ];

  system.primaryUser = config.dotfiles.user.name;
  users.users = lib.genAttrs hmUsers (name: {
    home = "/Users/${name}";
  });

  # A first switch moves existing files (e.g. ~/.zshrc) to the Trash instead of failing.
  home-manager.backupCommand = "${pkgs.darwin.trash}/bin/trash";
}
