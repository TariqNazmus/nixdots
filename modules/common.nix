{ pkgs, ... }:

{
  # Nix daemon & store settings
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    trusted-users = [
      "root"
      "@wheel"
    ];
  };
  # Nix & Unfree Settings
  nixpkgs.config.allowUnfree = true;

  # Compressed in-RAM swap (scales cleanly without a swap partition)
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  # Consolidated system fonts
  # Fonts used in your custom wezterm.lua

  fonts = {
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      nerd-fonts.symbols-only
      nerd-fonts.im-writing
      nerd-fonts.blex-mono
      maple-mono.NF
      fira-code
      terminus_font
      font-awesome
      material-icons
      noto-fonts
      noto-fonts-color-emoji
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-monochrome-emoji
    ];
    fontconfig.defaultFonts.monospace = [
      "JetBrainsMono Nerd Font"
      "Symbols Nerd Font Mono"
    ];
  };
  # Btrfs & SSD tuning (merges onto mounts in hardware-configuration.nix):
  # - compress=zstd: compresses new writes only (existing data stays untouched)
  # - noatime: skips access-time updates to cut Btrfs CoW & NVMe write wear
  # - autoScrub on "/": covers /, /home, and /nix (same Btrfs partition)
  # - Verify after reboot: findmnt -no TARGET,OPTIONS / /home /nix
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

    #Shims /bin and /usr/bin for third-party scripts with hardcoded shebangs

    envfs.enable = true;

    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };

    fstrim.enable = true;
  };
}
