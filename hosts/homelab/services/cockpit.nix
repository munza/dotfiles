# Cockpit: a web console for the machine, to restart services and containers,
# read logs, watch resources and open a terminal. Over Tailscale only, at
# http://homelab:9090; log in as munza with the console password. Lasting
# changes still go through this repo.
{ pkgs, ... }:
{
  services.cockpit = {
    enable = true;
    plugins = [ pkgs.cockpit-podman ];
    allowed-origins = [ "http://homelab:9090" ];
    # Plain HTTP, as Tailscale already encrypts the connection; this avoids
    # the warning for Cockpit's self-signed certificate.
    settings.WebService.AllowUnencrypted = true;
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 9090 ];

  services.homepage-dashboard.services = [
    {
      System = [
        {
          Cockpit = {
            href = "http://homelab:9090";
            description = "Services, containers, logs and a terminal";
            icon = "cockpit.svg";
          };
        }
      ];
    }
  ];
}
