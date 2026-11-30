# The UM790's hardware, from `nixos-generate-config --show-hardware-config`
# on the machine, minus the file systems (disko.nix has those).
{
  # Drivers needed to find the root disk at boot: NVMe, and USB for a rescue stick.
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "uas"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-amd" ];

  # Firmware for the AX210 Wi-Fi and the Radeon 780M, and CPU microcode updates.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
}
