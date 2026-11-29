# Git on top of the module's defaults: commits and tags signed with this Mac's
# SSH key. GitHub shows them as verified once the key is added there as a
# signing key; allowed_signers lets `git log --show-signature` verify them here.
{ config, ... }:
let
  key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIClmjQYW71nH0UVWGcHfjlPhUFIm2MJ6ql54SQUk8SWJ";
in
{
  programs.git = {
    signing = {
      format = "ssh";
      key = "~/.ssh/id_ed25519.pub";
      signByDefault = true;
    };
    settings.gpg.ssh.allowedSignersFile = "~/.config/git/allowed_signers";
  };

  xdg.configFile."git/allowed_signers".text = "${config.dotfiles.user.email} ${key}\n";
}
