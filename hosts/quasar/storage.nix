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
  boot.kernel.sysctl = {
    # Replace 10%/20% RAM ratios with fixed byte caps so USB/SD writes flush continuously
    "vm.dirty_background_bytes" = 67108864; # 64 MiB: start background writeback
    "vm.dirty_bytes" = 268435456; # 256 MiB: throttle writer until storage catches up
    "vm.dirty_writeback_centisecs" = 100; # Wake flusher every 1s (default 5s)
    "vm.dirty_expire_centisecs" = 500; # Flush dirty pages after 5s (default 30s)
  };
}
