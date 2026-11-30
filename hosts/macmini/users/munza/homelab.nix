# Reaching and updating hosts/homelab from this Mac:
#   ssh homelab
#   homelab-switch    build on the homelab, show the package diff, switch on yes
{ config, ... }:
{
  # Its Tailscale name (MagicDNS), so this works away from home too. On the
  # LAN without Tailscale: ssh munza@192.168.2.18.
  programs.ssh.settings."homelab" = {
    HostName = "homelab";
    User = "munza";
  };

  # Builds on the homelab itself, so this Mac needs no Linux builder. Its sudo
  # needs no password, as logins there are by key.
  home.shellAliases.homelab-switch = "nh os switch ${config.dotfiles.flakeDir} --hostname homelab --target-host homelab --build-host homelab --elevation-strategy passwordless --ask";
}
