# Tinycast's settings file: the host's config/tinycast/settings.json,
# linked to the checkout so the app's own saves land there. UserDefaults stays
# Tinycast's store and the file is a mirror that only the app can switch on:
# Settings → Backup → Settings File. Tinycast rewrites the file, so it stays
# plain JSON (no comments) and isn't generated from Nix. The app itself comes
# from its Homebrew cask.
{ flake, ... }:
flake.lib.mkModule {
  name = "tinycast";
  description = "Tinycast's settings file";
  enable = false;

  glue.dotfiles = {
    casks = [ "tinycast" ];
    configLinks = [ "tinycast/settings.json" ];
  };
}
