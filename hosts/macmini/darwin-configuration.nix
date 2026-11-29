# Tawsif's Mac mini. A real host built on the same modules as hosts/example;
# see that file for how to make your own.
{ flake, ... }:
{
  imports = [
    flake.darwinModules.default
    ./system/packages.nix
    ./system/homebrew.nix
    ./system/macos.nix
    ./system/hotkeys.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  networking.hostName = "macmini";

  dotfiles.user = {
    fullName = "Tawsif Aqib";
    email = "hello@tawsifaqib.com";
  };

  # Set once at install time; never bump on upgrade.
  system.stateVersion = 6;
}
