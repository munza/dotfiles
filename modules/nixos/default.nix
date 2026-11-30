# Entry point for a NixOS host: `imports = [ inputs.dotfiles.nixosModules.default ];`
# The host still declares its user account (users.users.<name>.isNormalUser,
# groups, SSH keys); this adds the home and zsh as the login shell.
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
  imports = [ flake.modules.common.home ];

  users.users = lib.genAttrs hmUsers (name: {
    home = "/home/${name}";
    description = lib.mkIf (name == config.dotfiles.user.name) config.dotfiles.user.fullName;
    shell = pkgs.zsh;
  });
  # A login shell must be enabled system-wide too; home-manager configures it.
  programs.zsh.enable = true;

  # A first switch renames files in the way (e.g. ~/.zshrc) instead of failing.
  home-manager.backupFileExtension = "before-home-manager";
}
