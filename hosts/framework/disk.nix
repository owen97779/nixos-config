# Running disko with this WIPES the disk below.
let
  mountOptions = [
    "compress=zstd"
    "noatime"
  ];
  mountAt = mountpoint: { inherit mountpoint mountOptions; };
in
{
  disko.devices.disk.main = {
    type = "disk";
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
        luks = {
          size = "100%";
          content = {
            type = "luks";
            name = "cryptroot";
            settings.allowDiscards = true;
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];
              mountpoint = "/btrfs";
              inherit mountOptions;
              subvolumes = {
                "/root" = mountAt "/";
                "/home" = mountAt "/home";
                "/nix" = mountAt "/nix";
                "/log" = mountAt "/var/log";
                "/snapshots" = { };
                "/swap" = {
                  mountpoint = "/.swapvol";
                  swap.swapfile.size = "36G";
                };
              };
            };
          };
        };
      };
    };
  };
}
