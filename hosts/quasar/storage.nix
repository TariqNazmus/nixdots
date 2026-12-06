{ ... }:

{
  # Btrfs & SSD tuning (merges onto mounts in hardware-configuration.nix):
  # - compress=zstd: compresses new writes only (existing data stays untouched)
  # - noatime: skips access-time updates to cut Btrfs CoW & NVMe write wear
  # - autoScrub on "/": covers /, /home, and /nix (same Btrfs partition)
  # - Verify mounts: findmnt -no TARGET,OPTIONS -t btrfs
  fileSystems = {
    "/".options = [
      "compress=zstd"
      "noatime"
    ];
    "/home".options = [
      "compress=zstd"
      "noatime"
    ];
    "/nix".options = [
      "compress=zstd"
      "noatime"
    ];
  };

  services = {
    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };

    fstrim.enable = true;
  };
}
