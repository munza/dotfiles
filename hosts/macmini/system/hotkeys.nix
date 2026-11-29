# macOS keyboard shortcuts turned off, so other apps can use them.
{
  system.defaults.CustomUserPreferences."com.apple.symbolichotkeys".AppleSymbolicHotKeys = {
    # ctrl+space: Select the previous input source (freed for the Rex leader key)
    "60" = {
      enabled = false;
      value = {
        parameters = [
          32
          49
          262144
        ];
        type = "standard";
      };
    };
    # cmd+space: Show Spotlight search (freed for TinyCast)
    "64" = {
      enabled = false;
      value = {
        parameters = [
          32
          49
          1048576
        ];
        type = "standard";
      };
    };
    # cmd+option+space: Show Finder search window
    "65" = {
      enabled = false;
      value = {
        parameters = [
          32
          49
          1572864
        ];
        type = "standard";
      };
    };
  };
}
