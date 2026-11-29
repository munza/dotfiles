# Jujutsu, signing your own commits with this Mac's SSH key, like git.nix.
{
  dotfiles.jujutsu.enable = true;

  programs.jujutsu.settings.signing = {
    behavior = "own";
    backend = "ssh";
    key = "~/.ssh/id_ed25519.pub";
  };
}
