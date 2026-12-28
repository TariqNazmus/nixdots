{ pkgs, ... }:

{
  imports = [
    # Machine-specific hardware & services (modules/common is wired by mkHost)
    ./hardware-configuration.nix
    ./bootloader.nix
    ./storage.nix
    ./drivers.nix
    ./power.nix
    ./networking.nix
    ./services.nix
  ];

  networking.hostName = "comet";

  environment.systemPackages = with pkgs; [
    cryptsetup
    hdparm
    smartmontools
    rsync
  ];

  # Do not change after initial install
  system.stateVersion = "26.11";
}
