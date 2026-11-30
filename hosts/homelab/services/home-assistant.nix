# Home Assistant, in a container. Over Tailscale only, at http://homelab:8123;
# the phone app connects the same way. Its data is in /var/lib/home-assistant.
#
# To update, bump the version below (releases: github.com/home-assistant/core)
# and run homelab-switch.
{ config, pkgs, ... }:
let
  # Custom integrations, pinned and mounted read-only, instead of HACS.
  # Waste Collection Schedule: bin days (packages/bins.yaml).
  wasteCollection = pkgs.fetchFromGitHub {
    owner = "mampfes";
    repo = "hacs_waste_collection_schedule";
    rev = "v2.36.0";
    hash = "sha256-uCWvglnDeJ4/QE1+gnLqM4i6tb5XVb7aQDQC3xOZjfg=";
  };
in
{
  virtualisation.oci-containers.containers.home-assistant = {
    image = "ghcr.io/home-assistant/home-assistant:2026.11.3";
    # The host's network, so it can find devices on the Wi-Fi.
    networks = [ "host" ];
    volumes = [
      "/var/lib/home-assistant:/config"
      # The main config and the automations kept in this repo, read-only.
      "${../config/home-assistant/configuration.yaml}:/config/configuration.yaml:ro"
      "${../config/home-assistant/packages}:/config/packages:ro"
      "${wasteCollection}/custom_components/waste_collection_schedule:/config/custom_components/waste_collection_schedule:ro"
      # Bluetooth, through the host's BlueZ.
      "/run/dbus:/run/dbus:ro"
    ];
    # For managing the Bluetooth adapter and spotting new devices by their DHCP
    # requests.
    capabilities = {
      NET_ADMIN = true;
      NET_RAW = true;
    };
    environment.TZ = config.time.timeZone;
  };

  systemd.tmpfiles.rules = [ "d /var/lib/home-assistant 0750 root root -" ];

  # The AX210's Bluetooth, for Bluetooth sensors.
  hardware.bluetooth.enable = true;

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8123 ];

  services.homepage-dashboard.services = [
    {
      Home = [
        {
          "Home Assistant" = {
            href = "http://homelab:8123";
            description = "Devices, automations and the alarm";
            icon = "home-assistant.svg";
          };
        }
      ];
    }
  ];
}
