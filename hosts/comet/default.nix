{ pkgs, ... }:

{
  imports = [
    # Machine-specific hardware & storage (modules/common is wired by mkHost)
    ./hardware-configuration.nix
    ./bootloader.nix
    ./storage.nix
    ./drivers.nix
    ./power.nix
    ./networking.nix
  ];

  networking.hostName = "comet";

  # Docker for GluetunBox VPN pool & scraping stack
  virtualisation.docker.enable = true;
  users.users.sadat.extraGroups = [ "docker" ];

  environment.systemPackages = with pkgs; [
    cryptsetup
    hdparm
    smartmontools
    rsync
  ];

  # Do not change after initial install
  system.stateVersion = "26.11";
}
