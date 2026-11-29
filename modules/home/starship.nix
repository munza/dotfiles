# Starship prompt. Defaults give a two-line prompt (path, git, nix-shell and
# command time on the first line, the prompt on the second) with Nerd Font
# icons. To edit the config by hand instead, set
#   dotfiles.starship.defaults = false;
# and keep config/starship.toml in your repo: it's linked into ~/.config
# whenever programs.starship.settings is empty, so edits apply at once.
{ flake, ... }:
flake.lib.mkModule {
  name = "starship";
  description = "the starship prompt";

  glue =
    { config, lib, ... }:
    {
      programs.starship.enable = true;
      dotfiles.configLinks = lib.mkIf (config.programs.starship.settings == { }) [ "starship.toml" ];
    };

  defaults = {
    # Nerd Font glyphs instead of emoji for every module's icon.
    programs.starship.presets = [ "nerd-font-symbols" ];

    programs.starship.settings = {
      format = ''
        $username$hostname$directory$git_branch$git_status$nix_shell$cmd_duration
        $character'';

      username.format = "[$user]($style) ";
      hostname = {
        ssh_only = true;
        format = "[@$hostname]($style) ";
      };
      directory = {
        truncation_length = 3;
        truncate_to_repo = true;
      };
      git_branch.format = "[$symbol$branch]($style) ";
      git_status.format = "([$all_status$ahead_behind]($style) )";
      nix_shell.format = "[$symbol$state]($style) ";
      cmd_duration = {
        min_time = 2000;
        format = "[$duration]($style) ";
      };
      character = {
        success_symbol = "[❯](green)";
        error_symbol = "[❯](red)";
      };
    };
  };
}
