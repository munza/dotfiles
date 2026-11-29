# Ghostty terminal. It loads ghostty/config from the shared config/ and then the
# host's config/, so you can edit settings in place; values there win over the
# ones set here. Theme
# and font are left to the host.
{ flake, ... }:
flake.lib.mkModule {
  name = "ghostty";
  description = "the Ghostty terminal";
  enable = false;

  glue =
    { config, pkgs, ... }:
    {
      programs.ghostty = {
        enable = true;
        # The macOS app; home-manager copies it to ~/Applications/Home Manager Apps.
        # Set to null to use the Homebrew cask instead.
        package = pkgs.ghostty-bin;
        settings = {
          # Shared first, then the host's, so its values win. `?` makes each optional.
          config-file = map (dir: "?${config.dotfiles.flakeDir}/${dir}/ghostty/config") [
            "config"
            config.dotfiles.configDir
          ];
        };
      };
    };

  defaults.programs.ghostty.settings = {
    # No tab bar or title bar; the window stays resizable from its edges.
    macos-titlebar-style = "hidden";
    # Option (⌥) works as Alt in terminal apps, instead of typing special characters.
    macos-option-as-alt = true;

    # Ghostty's ⌘K clears the screen; unbinding it passes it to herdr's command bar.
    keybind = [ "super+k=unbind" ];

    clipboard-read = "allow";
    clipboard-write = "allow";
  };
}
