# Tawsif's home on the homelab: the shell and CLI tools, for working over SSH.
# Git and Jujutsu commit unsigned, as this machine has no signing key.
{
  dotfiles.atuin.enable = true;
  dotfiles.btop.enable = true;
  dotfiles.jujutsu.enable = true;
  dotfiles.lazygit.enable = true;
  dotfiles.tree.enable = true;
  dotfiles.yazi.enable = true;

  # Nothing here needs them: no screen for fonts, no checkout for nh (deploys
  # come from the Mac), and no GitHub or GitLab work.
  dotfiles.fonts.enable = false;
  dotfiles.nh.enable = false;
  dotfiles.gh.enable = false;
  dotfiles.glab.enable = false;

  # Set once at install time; never bump on upgrade.
  home.stateVersion = "26.11";
}
