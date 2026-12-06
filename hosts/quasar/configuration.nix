{
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./storage.nix
  ];

  # Bootloader & Kernel
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "quasar";
  networking.networkmanager.enable = true;

  # GNOME Desktop & X11/Wayland
  services.xserver.enable = true;
  services.xserver.displayManager.gdm.enable = true;
  services.xserver.desktopManager.gnome.enable = true;
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Printing
  services.printing.enable = true;

  # Audio (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Programs & System Packages
  programs.firefox.enable = true;

  environment.systemPackages =
    let
      typstEnv = pkgs.typst.withPackages (
        ps: with ps; [
          cetz
          polylux
        ]
      );
    in
    with pkgs;
    [
      tree
      rustc
      cargo
      wget
      google-chrome
      brave
      qbittorrent
      gnomeExtensions.appindicator
      btop
      typstEnv
      f3
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.f3-gui
      tree-sitter # for nvim cli
      tinymist
      zathura
      libreoffice-fresh
    ];

  # qt = {
  #   # NOTE: for gnome only
  #   enable = true;
  #   platformTheme = "gnome";
  #   style = "adwaita-dark"; # or "adwaita" for light mode
  # };
  # Force Electron/Chrome apps to use native Wayland on GNOME
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  system.stateVersion = "26.05";
}
