# The living room TV's dashboard (github.com/munza/tv-dashboard), rendered on
# this machine at port 8090. Open over Tailscale at http://homelab:8090; on
# the LAN only the TV (192.168.2.34) can reach it.
#
# Its settings (time zones, and later stops, apps and tokens) are personal, so
# they stay out of both repos: /etc/tv-dashboard/config.yaml exists only on
# this machine, edited with `sudoedit /etc/tv-dashboard/config.yaml`, and is
# picked up without a restart. See config.example.yaml in the dashboard repo.
#
# To deploy a new version: push to that repo, then here run
# `nix flake update tv-dashboard` and homelab-switch.
{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  tvIp = "192.168.2.34";
  port = 8090;
in
{
  systemd.services.tv-dashboard = {
    description = "TV dashboard";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    environment = {
      PORT = toString port;
      TV_DASHBOARD_CONFIG = "/etc/tv-dashboard/config.yaml";
    };
    serviceConfig = {
      ExecStart = lib.getExe inputs.tv-dashboard.packages.${pkgs.stdenv.hostPlatform.system}.default;
      DynamicUser = true;
      Restart = "on-failure";
      # It only serves pages, so it gets no access to the rest of the system.
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      PrivateDevices = true;
      NoNewPrivileges = true;
    };
  };

  networking.firewall = {
    interfaces.tailscale0.allowedTCPPorts = [ port ];
    # The TV can't run Tailscale, so it alone gets in from the LAN.
    extraCommands = "iptables -A nixos-fw -p tcp -s ${tvIp} --dport ${toString port} -j nixos-fw-accept";
    extraStopCommands = "iptables -D nixos-fw -p tcp -s ${tvIp} --dport ${toString port} -j nixos-fw-accept || true";
  };

  services.homepage-dashboard.services = [
    {
      Home = [
        {
          "TV dashboard" = {
            href = "http://homelab:${toString port}";
            description = "What the living room TV shows";
            icon = "mdi-television";
          };
        }
      ];
    }
  ];
}
