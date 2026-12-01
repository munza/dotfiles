# Zigbee: the SONOFF Zigbee 3.0 USB Dongle Plus (ZBDongle-P, a TI CC2652P)
# driven by Zigbee2MQTT, which passes devices to Home Assistant through the
# Mosquitto MQTT broker. Home Assistant finds each device by itself
# (MQTT discovery); the broker is reachable only from this machine.
#
# Zigbee2MQTT's web page, for pairing devices, renaming them and updating
# their firmware, is over Tailscale only, at http://homelab:8080. Its data
# (the network's devices and keys) is in /var/lib/zigbee2mqtt.
#
# Pairing: open http://homelab:8080, press "Permit join (All)", then power on
# or reset the device.
{ lib, ... }:
let
  port = 8080;
in
{
  # A stable name for the dongle, whichever ttyUSB it gets (10c4:ea60 is its
  # USB serial chip).
  services.udev.extraRules = ''
    SUBSYSTEM=="tty", ATTRS{idVendor}=="10c4", ATTRS{idProduct}=="ea60", SYMLINK+="zigbee"
  '';

  services.mosquitto = {
    enable = true;
    listeners = [
      {
        address = "127.0.0.1";
        port = 1883;
        # Only programs on this machine can connect, so no passwords.
        settings.allow_anonymous = true;
        omitPasswordAuth = true;
        acl = [ "topic readwrite #" ];
      }
    ];
  };

  services.zigbee2mqtt = {
    enable = true;
    settings = {
      # The settings format this is written in, so Zigbee2MQTT doesn't
      # migrate it on every start.
      version = 5;
      # Home Assistant runs in a container, so the module can't tell.
      homeassistant.enabled = true;
      serial = {
        port = "/dev/zigbee";
        adapter = "zstack";
      };
      frontend = {
        enabled = true;
        inherit port;
      };
      # Shows devices that stop answering (a bulb switched off at the wall)
      # as unavailable in Home Assistant.
      availability.enabled = true;
      advanced = {
        # 20 sits between Wi-Fi channels 1, 6 and 11 on 2.4 GHz.
        channel = 20;
        # The network's encryption key, made once on first start (below) and
        # kept out of this repo. Zigbee2MQTT's own "GENERATE" can't be used:
        # this config is copied over on every start, so it would make a new
        # key each time and lose every device.
        network_key = "!secret.yaml network_key";
        # The network's IDs: random, but fixed, as changing them loses every
        # device. Not secret; the network broadcasts them.
        pan_id = 35653;
        ext_pan_id = [ 72 58 144 202 15 80 250 36 ];
        log_output = [ "console" ];
      };
    };
  };

  systemd.services.zigbee2mqtt = {
    after = [ "mosquitto.service" ];
    wants = [ "mosquitto.service" ];
    # The network's encryption key: random, made once, never replaced.
    preStart = ''
      if [ ! -e secret.yaml ]; then
        key=$(od -An -tu1 -N16 /dev/urandom | tr -s ' \n' ' ' | sed 's/^ //; s/ $//; s/ /, /g')
        printf 'network_key: [%s]\n' "$key" > secret.yaml
      fi
    '';
    # Any USB serial device, so it still works if the dongle is plugged into
    # another port.
    serviceConfig.DeviceAllow = lib.mkForce [ "char-ttyUSB rw" ];
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ port ];

  services.homepage-dashboard.services = [
    {
      Home = [
        {
          Zigbee2MQTT = {
            href = "http://homelab:${toString port}";
            description = "Zigbee devices: pairing, names, firmware";
            icon = "zigbee2mqtt.svg";
          };
        }
      ];
    }
  ];
}
