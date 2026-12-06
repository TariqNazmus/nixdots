{ ... }:

{
  imports = [
    # Machine-specific hardware & storage
    ./hardware-configuration.nix
    ./storage.nix
    ./bootloader.nix
    ./drivers.nix
    ./rgb.nix

    # Opt-in shared modules (modules/common is wired by mkHost)
    ../../modules/desktop
    ../../modules/desktop/gnome
    ../../modules/dev
    ../../modules/services/vpn-pia.nix
    ../../modules/f3.nix # TEMP:
  ];

  networking.hostName = "quasar";

  # Do not change after initial install
  system.stateVersion = "26.05";
}
