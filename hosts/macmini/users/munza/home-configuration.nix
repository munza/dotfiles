# Tawsif's home. Each imported file turns its tool on and holds its settings.
{
  imports = [
    ./aerospace.nix
    ./agents.nix
    ./atuin.nix
    ./bat.nix
    ./btop.nix
    ./claude-code.nix
    ./clamav.nix
    ./colima.nix
    ./ghostty.nix
    ./git.nix
    ./herdr.nix
    ./homelab.nix
    ./jujutsu.nix
    ./lazygit.nix
    ./neovim.nix
    ./opencode.nix
    ./pi.nix
    ./ssh.nix
    ./tinycast.nix
    ./tree.nix
    ./yazi.nix
    ./zed.nix
  ];

  # Set once at install time; never bump on upgrade.
  home.stateVersion = "26.05";
}
