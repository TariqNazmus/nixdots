{ pkgs, ... }:

{
  # Layer noatime onto / without hand-editing hardware-configuration.nix
  fileSystems."/".options = [ "noatime" ];

  # Keep /tmp in RAM, capped at 25% (~2 GiB) so it doesn't crowd Docker on 8 GB RAM
  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "25%";
  };

  # Ensure /srv/nas mountpoint exists for manual LUKS unlock
  systemd.tmpfiles.rules = [
    "d /srv/nas 0755 root root -"
  ];

  # Prevent aggressive head parking on the ST1000LM035 SMR drive (346k+ prior load cycles)
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", RUN+="${pkgs.hdparm}/bin/hdparm -B 254 /dev/%k"
  '';
}
