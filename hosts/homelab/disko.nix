# The UM790's single 1 TB NVMe: a 1 GB EFI partition for systemd-boot and ext4
# for everything else. nixos-anywhere wipes the disk and lays it out from this.
{
  disko.devices.disk.main = {
    type = "disk";
    # The only drive. With a second one in the other M.2 slot, switch to its
    # /dev/disk/by-id/ path so the names can't swap.
    device = "/dev/nvme0n1";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
}
