# Containers run with Podman, each declared as a systemd service through
# virtualisation.oci-containers in its own services/<name>.nix, with its data
# in /var/lib/<name>. They start on boot; see them with `systemctl status
# podman-<name>` and `journalctl -u podman-<name>`.
{
  virtualisation.podman = {
    enable = true;
    # Weekly removal of unused images and stopped containers.
    autoPrune.enable = true;
    # Containers find each other by name on Podman's networks.
    defaultNetwork.settings.dns_enabled = true;
  };

  # Podman's own DNS for container names listens on 1153 instead of 53, which
  # AdGuard Home needs; containers' queries to port 53 are redirected to it.
  virtualisation.containers.containersConf.settings.network.dns_bind_port = 1153;
  networking.firewall.interfaces."podman+".allowedUDPPorts = [ 1153 ];

  virtualisation.oci-containers.backend = "podman";
}
