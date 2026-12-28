{ lib, pkgs, ... }:

let
  nas-unlock = pkgs.writeShellScriptBin "nas-unlock" ''
    set -euo pipefail

    if [ "$(id -u)" -ne 0 ]; then
      echo "Run with sudo: sudo nas-unlock" >&2
      exit 1
    fi

    if [ ! -b /dev/mapper/comet_nas ]; then
      ${pkgs.cryptsetup}/bin/cryptsetup luksOpen /dev/sda3 comet_nas
    fi

    mkdir -p /srv/nas
    if ! ${pkgs.util-linux}/bin/mountpoint -q /srv/nas; then
      ${pkgs.util-linux}/bin/mount -o noatime /dev/mapper/comet_nas /srv/nas
    fi

    # Ensure top-level mountpoint is writable by sadat without recursing over 600 GB
    if [ "$(stat -c '%U' /srv/nas)" = "root" ]; then
      chown sadat:users /srv/nas
    fi

    systemctl start samba-smbd.service
    echo "NAS unlocked, mounted at /srv/nas, and Samba started (smb://192.168.0.179/nas)."
  '';

  nas-lock = pkgs.writeShellScriptBin "nas-lock" ''
    set -euo pipefail

    if [ "$(id -u)" -ne 0 ]; then
      echo "Run with sudo: sudo nas-lock" >&2
      exit 1
    fi

    systemctl stop samba-smbd.service 2>/dev/null || true

    if ${pkgs.util-linux}/bin/mountpoint -q /srv/nas; then
      ${pkgs.util-linux}/bin/umount /srv/nas
    fi

    if [ -b /dev/mapper/comet_nas ]; then
      ${pkgs.cryptsetup}/bin/cryptsetup luksClose comet_nas
    fi

    echo "Samba stopped, /srv/nas unmounted, and LUKS volume closed."
  '';
in
{
  # 1. Docker with log rotation + weekly prune (protects 64G / and aging SMR HDD)
  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
    daemon.settings = {
      log-driver = "json-file";
      log-opts = {
        max-size = "10m";
        max-file = "3";
      };
    };
  };
  users.users.sadat.extraGroups = [ "docker" ];

  # 2. Declarative Redis (LAN-firewalled to 192.168.0.0/24; bind 0.0.0.0 avoids DHCP boot race)
  services.redis.servers.noveltreader = {
    enable = true;
    port = 6379;
    bind = "0.0.0.0";
    save = [
      [
        300
        10
      ]
      [
        60
        10000
      ]
    ];
    settings = {
      rdbchecksum = "yes";
      protected-mode = "no";
    };
  };

  # 3. Samba (SMB) for /srv/nas — stays stopped at boot until `sudo nas-unlock` starts it
  services.samba = {
    enable = true;
    openFirewall = false; # Restricted to 192.168.0.0/24 below
    nmbd.enable = false;
    winbindd.enable = false;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "comet NAS";
        "security" = "user";
        "hosts allow" = "192.168.0. 127.0.0.1 localhost";
        "hosts deny" = "0.0.0.0/0";
        "map to guest" = "never";
        "server min protocol" = "SMB3";
      };
      nas = {
        "path" = "/srv/nas";
        "valid users" = "sadat";
        "force user" = "sadat";
        "force group" = "users";
        "browseable" = "yes";
        "read only" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
      };
    };
  };

  # Keep Samba off at boot since /srv/nas is manually unlocked via `sudo nas-unlock`
  systemd.services.samba-smbd.wantedBy = lib.mkForce [ ];

  # 4. Persistent spool dir for Bronze overflow when quasar is asleep
  systemd.tmpfiles.rules = [
    "d /var/lib/noveltreader 0755 sadat users -"
    "d /var/lib/noveltreader/bronze-spool 0755 sadat users -"
  ];

  # 5. LAN-only firewall (192.168.0.0/24) for Redis, Scrapyd, GluetunBox, and Samba
  networking.firewall.extraCommands = ''
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 445 -j nixos-fw-accept
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 6379 -j nixos-fw-accept
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 6800 -j nixos-fw-accept
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 18900 -j nixos-fw-accept
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 18881:18890 -j nixos-fw-accept
  '';

  environment.systemPackages = with pkgs; [
    nas-unlock
    nas-lock
    curl
    jq
    htop
  ];
}
