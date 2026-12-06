{
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ../../modules/desktop/gnome
    ./hardware-configuration.nix
    ./storage.nix
  ];

  # Bootloader & Kernel
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "quasar";

  # qt = {
  #   # NOTE: for gnome only
  #   enable = true;
  #   platformTheme = "gnome";
  #   style = "adwaita-dark"; # or "adwaita" for light mode
  # };
  system.stateVersion = "26.05";
}
