{ lib, ... }:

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

  # Declaratively ensure /swap exists as a no-CoW Btrfs subvolume
  systemd.tmpfiles.rules = [
    "v /swap 0700 root root -"
    "h /swap - - - - +C"
  ];

  # Replace fleet zramSwap with zswap + 32 GiB Btrfs swapfile on 980 PRO
  zramSwap.enable = lib.mkForce false;

  boot.zswap = {
    enable = true;
    compressor = "zstd";
    maxPoolPercent = 35; # ~2.6 GiB compressed RAM cache in front of SSD swap
    shrinkerEnabled = true; # Evict cold pages to NVMe under pressure
  };

  swapDevices = [
    {
      device = "/swap/swapfile";
      size = 32 * 1024; # 32 GiB
    }
  ];

  services = {
    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };

    fstrim.enable = true;

    earlyoom = {
      enable = true;
      enableNotifications = true;
      freeSwapThreshold = 15; # ~27 GiB usable swap before catching runaway leaks
    };
  };

  boot.kernel.sysctl = {
    # Replace 10%/20% RAM ratios with fixed byte caps so USB/SD writes flush continuously
    "vm.dirty_background_bytes" = 67108864; # 64 MiB: start background writeback
    "vm.dirty_bytes" = 268435456; # 256 MiB: throttle writer until storage catches up
    "vm.dirty_writeback_centisecs" = 100; # Wake flusher every 1s (default 5s)
    "vm.dirty_expire_centisecs" = 500; # Flush dirty pages after 5s (default 30s)

    # Favor compressing/evicting idle anonymous pages over dropping file cache, low NVMe latency
    "vm.swappiness" = 130;
    "vm.page-cluster" = 0;
  };
}
