# Homepage: the start page for the homelab, with a tile for each service and
# the machine's CPU, memory and disk. Over Tailscale only, at
# http://homelab:8082. Each service adds its own tile in its own file, under
# services.homepage-dashboard.services.
{
  services.homepage-dashboard = {
    enable = true;
    # The names the page may be opened by; others are refused.
    allowedHosts = "homelab:8082,localhost:8082,127.0.0.1:8082";
    settings = {
      title = "Homelab";
      headerStyle = "clean";
    };
    widgets = [
      {
        resources = {
          cpu = true;
          memory = true;
          disk = "/";
          uptime = true;
        };
      }
    ];
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8082 ];
}
