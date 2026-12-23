{ lib, ... }:

{
  # DHCP on USB 3.0 Gigabit Ethernet regardless of USB port naming
  networking.useDHCP = lib.mkDefault true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.sadat.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPXcVYU9rmQZRZ3Lofv2bJp44yH0gyivW/rFBchBbZe5 sadat@quasar"
  ];
}
