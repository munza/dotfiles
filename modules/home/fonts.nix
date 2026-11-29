# Fonts, copied by home-manager into ~/Library/Fonts/HomeManager. Defaults
# install the Nerd Font builds of Maple Mono and JetBrains Mono, so eza and
# starship icons render. Each app picks its font in the host's settings, e.g.
#   programs.ghostty.settings.font-family = "Maple Mono NF";
# Add more fonts in your host with home.packages.
{ flake, ... }:
flake.lib.mkModule {
  name = "fonts";
  description = "fonts";

  defaults =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.maple-mono.NF
        pkgs.nerd-fonts.jetbrains-mono
      ];
    };
}
