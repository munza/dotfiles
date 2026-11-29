# Ghostty look on top of the module's defaults: Maple Mono from the fonts
# module, with JetBrains Mono for any glyph it lacks.
{
  dotfiles.ghostty.enable = true;

  programs.ghostty.settings = {
    theme = "dark:Terafox,light:Dayfox";
    font-family = [
      "Maple Mono NF"
      "JetBrainsMono Nerd Font Mono"
    ];
    font-size = 15;
  };
}
