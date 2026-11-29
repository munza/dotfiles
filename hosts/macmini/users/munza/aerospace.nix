# AeroSpace on top of the module's defaults: apps that misbehave when tiled
# float instead.
{
  dotfiles.aerospace.enable = true;

  programs.aerospace.settings = {
    on-window-detected =
      map
        (app: {
          "if".app-name-regex-substring = app;
          run = [ "layout floating" ];
        })
        [
          "finder"
          "opensuperwhisper"
        ];
  };
}
