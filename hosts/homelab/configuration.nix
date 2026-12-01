# Minisforum UM790 Pro (Ryzen 9 7940HS), the homelab server. Installed and
# updated from the Mac over SSH; see README.md.
#
# Hardware is in hardware.nix, the disk layout in disko.nix. Wi-Fi credentials
# aren't in the repo: the install
# copies a NetworkManager profile into /etc/NetworkManager/system-connections.
{
  flake,
  inputs,
  pkgs,
  ...
}:
let
  # The Mac's key, for logging in and deploying.
  macmini = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIClmjQYW71nH0UVWGcHfjlPhUFIm2MJ6ql54SQUk8SWJ";
in
{
  imports = [
    flake.nixosModules.default
    inputs.disko.nixosModules.disko
    ./containers.nix
    ./disko.nix
    ./hardware.nix
    ./services/adguard.nix
    ./services/cockpit.nix
    ./services/home-assistant.nix
    ./services/homepage.nix
    ./services/tv-dashboard.nix
    ./services/zigbee.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = "homelab";

  dotfiles.user = {
    fullName = "Tawsif Aqib";
    email = "hello@tawsifaqib.com";
  };

  time.timeZone = "Europe/Amsterdam";

  boot.loader.systemd-boot = {
    enable = true;
    # Old generations stay bootable without filling the 1 GB EFI partition.
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # Compressed swap in RAM instead of a swap partition.
  zramSwap.enable = true;

  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  # Reachable as `homelab` on the tailnet. Joined once by hand with
  # `sudo tailscale up`; the login is kept in /var/lib/tailscale. The port
  # lets devices connect directly rather than through Tailscale's relays.
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.munza = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    openssh.authorizedKeys.keys = [ macmini ];
  };
  # The account has no password, as logins are by key only, so sudo can't ask for one.
  security.sudo.wheelNeedsPassword = false;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Lets `nixos-rebuild --target-host` from the Mac copy builds over SSH.
    trusted-users = [ "@wheel" ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nix.optimise.automatic = true;

  # For the package diff that `nh os switch` from the Mac shows before switching.
  environment.systemPackages = [ pkgs.dix ];

  # Set once at install time; never bump on upgrade.
  system.stateVersion = "27.05";
}
