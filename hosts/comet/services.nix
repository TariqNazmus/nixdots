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

  nt-tui = pkgs.writeShellScriptBin "nt-tui" ''
    exec ${pkgs.process-compose}/bin/process-compose attach -U -u /run/noveltreader/pc.sock "$@"
  '';

  deployUnits = [
    "gluetunbox-pool"
    "gluetunbox-vpn-agent"
    "noveltreader-scraper"
    "redis-noveltreader"
  ];
in
{
  # 1. Docker with log rotation, weekly prune, and explicit DNS (protects 64G / and SMR HDD)
  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
    daemon.settings = {
      dns = [
        "1.1.1.1"
        "8.8.8.8"
      ];
      log-driver = "json-file";
      log-opts = {
        max-size = "10m";
        max-file = "3";
      };
    };
  };
  users.users.sadat.extraGroups = [ "docker" ];

  # 2. Runtime libs for uv-managed Python wheels + Patchright/Playwright/Camoufox headless browsers
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      glib
      nss
      nspr
      atk
      at-spi2-atk
      at-spi2-core
      cups
      dbus
      libdrm
      expat
      libxkbcommon
      pango
      cairo
      alsa-lib
      mesa
      libgbm
      gtk3
      gdk-pixbuf
      freetype
      fontconfig
      systemd
      libpulseaudio
      pciutils
      libx11
      libxcb
      libxcomposite
      libxcursor
      libxdamage
      libxext
      libxfixes
      libxi
      libxrandr
      libxrender
      libxshmfence
      libxtst
      libxscrnsaver
      libxxf86vm
    ];
  };

  # 3. Declarative Redis (LAN-firewalled to 192.168.0.0/24; bind 0.0.0.0 avoids DHCP boot race)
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

  # 4. GluetunBox Docker VPN Pool (boot-time compose start/stop)
  systemd.services.gluetunbox-pool = {
    description = "GluetunBox Docker VPN Pool";
    after = [
      "network-online.target"
      "docker.service"
    ];
    wants = [
      "network-online.target"
      "docker.service"
    ];
    wantedBy = [ "multi-user.target" ];
    path = [
      pkgs.docker
      pkgs.docker-compose
      pkgs.uv
    ];

    unitConfig = {
      ConditionPathExists = "/home/sadat/Projects/GluetunBox/.venv/bin/vpn-pool";
    };

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      User = "sadat";
      Group = "users";
      WorkingDirectory = "/home/sadat/Projects/GluetunBox";
      # Regenerate docker-compose.pool.yml from comet's .env before starting
      ExecStartPre = "/home/sadat/Projects/GluetunBox/.venv/bin/vpn-pool compose -o docker-compose.pool.yml";
      # Fast boot (no --build on every reboot)
      ExecStart = "${pkgs.docker}/bin/docker compose -f docker-compose.pool.yml up -d --remove-orphans";
      ExecStop = "${pkgs.docker}/bin/docker compose -f docker-compose.pool.yml down";
    };
  };

  # 5. GluetunBox vpn-agent (loopback 127.0.0.1:18950 only)
  systemd.services.gluetunbox-vpn-agent = {
    description = "GluetunBox VPN Agent";
    after = [
      "network-online.target"
      "docker.service"
      "gluetunbox-pool.service"
    ];
    wants = [
      "network-online.target"
      "docker.service"
      "gluetunbox-pool.service"
    ];
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.docker ];

    unitConfig = {
      ConditionPathExists = "/home/sadat/Projects/GluetunBox/.venv/bin/vpn-agent";
    };

    serviceConfig = {
      Type = "simple";
      User = "sadat";
      Group = "users";
      WorkingDirectory = "/home/sadat/Projects/GluetunBox";
      EnvironmentFile = "/home/sadat/Projects/GluetunBox/.env";
      ExecStart = "/home/sadat/Projects/GluetunBox/.venv/bin/vpn-agent";
      Restart = "on-failure";
      RestartSec = 5;
      KillSignal = "SIGTERM";
    };
  };

  # 6. NovelTReader headless process-compose scraper stack (attach live via `nt-tui`)
  systemd.services.noveltreader-scraper = {
    description = "NovelTReader Scraper Stack (process-compose headless)";
    after = [
      "network-online.target"
      "redis-noveltreader.service"
      "gluetunbox-pool.service"
      "gluetunbox-vpn-agent.service"
    ];
    wants = [
      "network-online.target"
      "redis-noveltreader.service"
      "gluetunbox-pool.service"
      "gluetunbox-vpn-agent.service"
    ];
    wantedBy = [ "multi-user.target" ];
    path = [
      pkgs.uv
      pkgs.process-compose
      pkgs.bash
      pkgs.coreutils
      pkgs.xorg-server
    ];

    unitConfig = {
      ConditionPathExists = "/home/sadat/Projects/NovelTReader/process-compose.comet.yaml";
    };

    serviceConfig = {
      Type = "simple";
      User = "sadat";
      Group = "users";
      WorkingDirectory = "/home/sadat/Projects/NovelTReader";
      RuntimeDirectory = "noveltreader";
      RuntimeDirectoryMode = "0755";
      ExecStart = "${pkgs.process-compose}/bin/process-compose up -f /home/sadat/Projects/NovelTReader/process-compose.comet.yaml -t=false -U -u /run/noveltreader/pc.sock";
      Restart = "on-failure";
      RestartSec = "5s";
      TimeoutStopSec = "30s";
      KillSignal = "SIGTERM";
    };
  };

  # 7. Samba (SMB) for /srv/nas — stays stopped at boot until `sudo nas-unlock` starts it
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

  # 8. Persistent spool dir for Bronze overflow when quasar is asleep
  systemd.tmpfiles.rules = [
    "d /var/lib/noveltreader 0755 sadat users -"
    "d /var/lib/noveltreader/bronze-spool 0755 sadat users -"
  ];

  # 9. LAN-only firewall (192.168.0.0/24) for Samba, Redis, Scrapyd, and GluetunBox pool
  networking.firewall.extraCommands = ''
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 445 -j nixos-fw-accept
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 6379 -j nixos-fw-accept
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 6800 -j nixos-fw-accept
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 18900 -j nixos-fw-accept
    iptables -A nixos-fw -s 192.168.0.0/24 -p tcp --dport 18881:18890 -j nixos-fw-accept
  '';

  # 10. Scoped NOPASSWD sudo for deploy scripts (4 units only, with or without .service suffix)
  security.sudo.extraRules = [
    {
      users = [ "sadat" ];
      commands = lib.concatMap (
        unit:
        lib.concatMap
          (action: [
            {
              command = "/run/current-system/sw/bin/systemctl ${action} ${unit}";
              options = [ "NOPASSWD" ];
            }
            {
              command = "/run/current-system/sw/bin/systemctl ${action} ${unit}.service";
              options = [ "NOPASSWD" ];
            }
          ])
          [
            "restart"
            "start"
            "stop"
            "status"
          ]
      ) deployUnits;
    }
  ];

  environment.systemPackages = with pkgs; [
    nas-unlock
    nas-lock
    nt-tui
    uv
    process-compose
    xorg-server
    git
    rsync
    curl
    jq
    htop
  ];
}
