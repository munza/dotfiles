# Tinycast's settings file, linked to the checkout so the app's own saves land
# in hosts/macmini/config/tinycast/settings.json. UserDefaults stays Tinycast's
# store and the file is a mirror that only the app can switch on: Settings →
# Backup → Settings File. Tinycast rewrites the file, so it stays plain JSON
# (no comments) and isn't generated from Nix.
{
  dotfiles.configLinks = [ "tinycast/settings.json" ];
}
