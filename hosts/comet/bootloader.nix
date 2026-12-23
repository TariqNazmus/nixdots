{ lib, pkgs, ... }:

{
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";
  boot.loader.timeout = 2;

  boot.loader.limine = {
    enable = true;
    efiSupport = true;
    maxGenerations = 15;
  };

  environment.systemPackages = with pkgs; [
    efibootmgr
  ];
}
