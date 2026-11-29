# atuin: shell history in a searchable database, on Ctrl-R. The up arrow keeps
# zsh's history-substring search. History stays on this Mac until you run
# `atuin register` or `atuin login`, which turns on end-to-end encrypted sync
# between Macs.
{ flake, ... }:
flake.lib.mkModule {
  name = "atuin";
  description = "atuin";
  enable = false;

  glue = {
    programs.atuin = {
      enable = true;
      flags = [ "--disable-up-arrow" ];
    };
    # Hands Ctrl-R to atuin; fzf keeps Ctrl-T and Alt-C.
    programs.fzf.historyWidget.command = "";
  };

  defaults.programs.atuin.settings = {
    style = "compact";
    inline_height = 20;
    # Nix updates it.
    update_check = false;
  };
}
