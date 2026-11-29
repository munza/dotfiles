# Homebrew casks a home module needs, e.g. dotfiles.casks = [ "zed" ]; for apps
# nixpkgs doesn't ship well. The darwin Homebrew module installs every user's.
{ lib, ... }:
{
  options.dotfiles.casks = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    example = [ "zed" ];
    description = "Homebrew casks to install for this user's modules.";
  };
}
