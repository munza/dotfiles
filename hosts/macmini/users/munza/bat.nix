# bat in Nightfox and Dayfox, matching Ghostty, Zed and Neovim; the module
# switches between them with macOS's appearance.
{ pkgs, ... }:
let
  nightfox = pkgs.vimPlugins.nightfox-nvim;
in
{
  programs.bat = {
    themes = {
      nightfox = {
        src = nightfox;
        file = "extra/nightfox/nightfox.tmTheme";
      };
      dayfox = {
        src = nightfox;
        file = "extra/dayfox/dayfox.tmTheme";
      };
    };
    config = {
      theme-dark = "nightfox";
      theme-light = "dayfox";
    };
  };
}
