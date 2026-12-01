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
    # Waits for the network, so its first fetches after a boot don't fail.
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    environment = {
      PORT = toString port;
      TV_DASHBOARD_CONFIG = "/etc/tv-dashboard/config.yaml";
    };
    serviceConfig = {
      ExecStart = lib.getExe inputs.tv-dashboard.packages.${pkgs.stdenv.hostPlatform.system}.default;
      DynamicUser = true;
      # /var/lib/tv-dashboard ($STATE_DIRECTORY): the year's prayer times,
      # translated news and recent exchange rates, kept so a restart or an
      # outage loses nothing.
      StateDirectory = "tv-dashboard";
      Restart = "on-failure";
      # It only serves pages, so it gets no access to the rest of the system.
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      PrivateDevices = true;
      NoNewPrivileges = true;
    };
  };

  # The TV runs the dashboard as a sideloaded app, which needs Developer Mode;
  # LG ends a Developer Mode session after about 50 hours unless it's renewed,
  # and then the app is removed. The session token is personal, so it lives
  # only here, in /var/lib/tv-devmode/token (from the TV's
  # /var/luna/preferences/devmode_enabled; it changes if Developer Mode is
  # turned off and on again).
  systemd.services.tv-devmode-keepalive = {
    description = "Renew the TV's Developer Mode session";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      LoadCredential = "token:/var/lib/tv-devmode/token";
      DynamicUser = true;
    };
    script = ''
      ${lib.getExe pkgs.curl} --fail --silent --show-error --max-time 30 \
        --url "https://developer.lge.com/secure/ResetDevModeSession.dev?sessionToken=$(cat "$CREDENTIALS_DIRECTORY/token")"
    '';
  };
  systemd.timers.tv-devmode-keepalive = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 00/12:00:00";
      RandomizedDelaySec = "1h";
      Persistent = true;
    };
  };

  # Family photos for the dashboard's photo panel: copy pictures (JPEG, PNG,
  # WebP) in with `scp *.jpg homelab:/srv/family-photos/`. They stay on this
  # machine; the dashboard only reads them.
  systemd.tmpfiles.rules = [ "d /srv/family-photos 0755 munza users -" ];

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
