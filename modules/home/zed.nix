# Zed editor; theme and font are left to the host. settings.json and
# keymap.json stay writable: changes made in Zed are kept, and only the keys
# set here are re-applied on rebuild. Defaults turn telemetry off, format on
# save, show git status and errors on tabs and in the panels, and set up Nix
# editing (nixd, formatting with nixfmt).
#
# Zed itself comes from the Homebrew cask (prebuilt, updates itself), which the
# Homebrew module adds when this is on: nixpkgs' zed-editor is often not in the
# binary cache after an update, so a switch would compile it. With no Nix
# wrapper, the tools Zed runs go on the shell's PATH. To use nixpkgs' build
# instead, set programs.zed-editor.package = pkgs.zed-editor.
{ flake, ... }:
flake.lib.mkModule {
  name = "zed";
  description = "the Zed editor";
  enable = false;

  glue =
    { config, lib, ... }:
    {
      programs.zed-editor = {
        enable = true;
        package = null;
      };
      # nixpkgs names the CLI zeditor, since another program is called zed.
      home.shellAliases.zed = lib.mkIf (config.programs.zed-editor.package != null) "zeditor";
      dotfiles.casks = lib.mkIf (config.programs.zed-editor.package == null) [ "zed" ];
    };

  defaults =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.nixd
        pkgs.nixfmt
      ];
      programs.zed-editor = {
        extensions = [ "nix" ];

        userSettings = {
          telemetry = {
            diagnostics = false;
            metrics = false;
          };
          format_on_save = "on";
          show_whitespaces = "trailing";
          indent_guides.coloring = "indent_aware";
          colorize_brackets = true;
          vertical_scroll_margin = 4;
          horizontal_scroll_margin = 8;
          # Hides secrets in files like .env.
          redact_private_values = true;

          # Git status and errors on tabs and in the panels.
          tabs = {
            file_icons = true;
            git_status = true;
            show_diagnostics = "errors";
          };
          project_panel = {
            git_status_indicator = true;
            diagnostic_badges = true;
            show_diagnostics = "errors";
          };
          git_panel = {
            tree_view = true;
            file_icons = true;
            show_count_badge = true;
            collapse_untracked_diff = true;
          };

          languages.Nix.language_servers = [
            "nixd"
            "!nil"
          ];
          lsp.nixd.initialization_options.formatting.command = [ "nixfmt" ];
        };
      };
    };
}
