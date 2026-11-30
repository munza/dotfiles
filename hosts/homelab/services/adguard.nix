# AdGuard Home: DNS with ad and tracker blocking for every device on the Wi-Fi.
# The router hands out this machine (192.168.2.18) as the only DNS server.
#
# DNS (53) is open on the LAN; the web UI (port 3000) only over Tailscale, at
# http://homelab:3000, with no login, as the tailnet is only your devices.
# Changes made in the UI stick; the settings below are merged back in on every
# restart. This machine itself keeps using the router's DNS, so a broken
# AdGuard can't block its own fix.
{
  services.adguardhome = {
    enable = true;
    mutableSettings = true;
    settings = {
      http.address = "0.0.0.0:3000";
      dns = {
        # Encrypted, so the ISP can't see or change lookups.
        upstream_dns = [
          "https://dns.quad9.net/dns-query"
          "https://cloudflare-dns.com/dns-query"
        ];
        # Plain DNS, only to look up the upstreams' own addresses.
        bootstrap_dns = [
          "9.9.9.9"
          "1.1.1.1"
        ];
        enable_dnssec = true;
      };
      filtering = {
        protection_enabled = true;
        filtering_enabled = true;
      };
      filters = [
        {
          id = 1;
          enabled = true;
          name = "AdGuard DNS filter";
          url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
        }
        {
          id = 2;
          enabled = true;
          name = "HaGeZi Multi Normal";
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/multi.txt";
        }
      ];
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
    interfaces.tailscale0.allowedTCPPorts = [ 3000 ];
  };

  services.homepage-dashboard.services = [
    {
      Network = [
        {
          "AdGuard Home" = {
            href = "http://homelab:3000";
            description = "Ad and tracker blocking";
            icon = "adguard-home.svg";
            widget = {
              type = "adguard";
              url = "http://localhost:3000";
            };
          };
        }
      ];
    }
  ];
}
