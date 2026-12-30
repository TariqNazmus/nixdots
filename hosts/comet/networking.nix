{ lib, ... }:

{
  # Use systemd-networkd instead of dhcpcd for reliable USB Ethernet hotplug recovery
  networking.useDHCP = lib.mkForce false;
  networking.useNetworkd = true;

  systemd.network.networks = {
    "10-usb-lan" = {
      matchConfig.MACAddress = "70:19:88:88:0a:b8";
      networkConfig.DHCP = "yes";
      linkConfig.RequiredForOnline = "routable";
    };

    # Fallback if the USB Ethernet adapter is ever replaced
    "20-wired-fallback" = {
      matchConfig = {
        Type = "ether";
        Kind = "!*";
      };
      networkConfig.DHCP = "yes";
      linkConfig.RequiredForOnline = "no";
    };
  };

  # Prevent USB autosuspend from resetting the wch.cn (1a86:e397) cdc_ether adapter
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="1a86", ATTR{idProduct}=="e397", ATTR{power/control}="on"
  '';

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
