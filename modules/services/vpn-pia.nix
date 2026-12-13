{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  # Declarative IPv4 + IPv6 Kill Switch & optional Desktop Notification helper
  pia-ks = pkgs.writeShellScriptBin "pia-ks" ''
    ACTION="''${1:-status}"

    if [ "$(id -u)" -eq 0 ]; then
      IPT="${pkgs.iptables}/bin/iptables"
      IP6T="${pkgs.iptables}/bin/ip6tables"
    else
      IPT="sudo ${pkgs.iptables}/bin/iptables"
      IP6T="sudo ${pkgs.iptables}/bin/ip6tables"
    fi

    notify() {
      if [ -n "''${DISPLAY:-}" ] || [ -n "''${WAYLAND_DISPLAY:-}" ]; then
        ${pkgs.libnotify}/bin/notify-send "$@" 2>/dev/null || true
      fi
    }

    case "$ACTION" in
      on)
        # IPv4 kill switch
        $IPT -N PIA-KILLSWITCH 2>/dev/null || $IPT -F PIA-KILLSWITCH
        $IPT -A PIA-KILLSWITCH -o lo -j ACCEPT
        $IPT -A PIA-KILLSWITCH -o pia -j ACCEPT
        $IPT -A PIA-KILLSWITCH -d 192.168.0.0/16,10.0.0.0/8,172.16.0.0/12 -j ACCEPT
        $IPT -A PIA-KILLSWITCH -p udp --dport 1337 -j ACCEPT
        $IPT -A PIA-KILLSWITCH -j REJECT
        $IPT -C OUTPUT -j PIA-KILLSWITCH 2>/dev/null || $IPT -I OUTPUT 1 -j PIA-KILLSWITCH

        # IPv6 kill switch
        $IP6T -N PIA-KILLSWITCH 2>/dev/null || $IP6T -F PIA-KILLSWITCH
        $IP6T -A PIA-KILLSWITCH -o lo -j ACCEPT
        $IP6T -A PIA-KILLSWITCH -o pia -j ACCEPT
        $IP6T -A PIA-KILLSWITCH -j REJECT
        $IP6T -C OUTPUT -j PIA-KILLSWITCH 2>/dev/null || $IP6T -I OUTPUT 1 -j PIA-KILLSWITCH

        notify -u critical -i network-vpn-symbolic "PIA Kill Switch Enabled" "All non-VPN traffic (IPv4 + IPv6) is now blocked."
        echo "Kill switch ENABLED (non-VPN IPv4 + IPv6 traffic blocked)."
        ;;
      off)
        $IPT -D OUTPUT -j PIA-KILLSWITCH 2>/dev/null || true
        $IPT -F PIA-KILLSWITCH 2>/dev/null || true
        $IPT -X PIA-KILLSWITCH 2>/dev/null || true

        $IP6T -D OUTPUT -j PIA-KILLSWITCH 2>/dev/null || true
        $IP6T -F PIA-KILLSWITCH 2>/dev/null || true
        $IP6T -X PIA-KILLSWITCH 2>/dev/null || true

        notify -u normal -i changes-allow-symbolic "PIA Kill Switch Disabled" "Direct internet traffic is allowed."
        echo "Kill switch DISABLED."
        ;;
      status)
        if $IPT -C OUTPUT -j PIA-KILLSWITCH 2>/dev/null && $IP6T -C OUTPUT -j PIA-KILLSWITCH 2>/dev/null; then
          echo "Kill switch: ACTIVE (IPv4 + IPv6)"
        elif $IPT -C OUTPUT -j PIA-KILLSWITCH 2>/dev/null || $IP6T -C OUTPUT -j PIA-KILLSWITCH 2>/dev/null; then
          echo "Kill switch: PARTIAL (run 'pia-ks on' or 'pia-ks off' to resync)"
        else
          echo "Kill switch: INACTIVE"
        fi
        ;;
      *)
        echo "Usage: pia-ks [on|off|status]"
        ;;
    esac
  '';
in
{
  imports = [ inputs.pia.nixosModules.default ];

  services.pia = {
    enable = true;
    protocol = "wireguard";
    credentials.credentialsFile = "/etc/nixos/pia-credentials";

    autoConnect = {
      enable = true;
      region = "bangladesh";
    };

    portForwarding.enable = true;
    dns.enable = true;
  };

  # Resilient connect wrapper: retries transient curl/API failures (e.g. exit 23),
  # and fails closed into kill-switch ON if all attempts fail.
  systemd.services.pia-vpn = {
    restartIfChanged = false; # Don't tear down an active VPN tunnel on rebuilds
    serviceConfig.TimeoutStartSec = "60s"; # Cap retry loop so nh os test/switch never hangs

    script = lib.mkForce ''
      set -euo pipefail

      export PIA_USER=$(head -n1 /etc/nixos/pia-credentials)
      export PIA_PASS=$(tail -n1 /etc/nixos/pia-credentials)

      # Ensure kill switch doesn't block PIA's HTTPS/DNS auth during handshake
      ${pia-ks}/bin/pia-ks off >/dev/null 2>&1 || true

      for attempt in 1 2 3 4 5; do
        if [ "$attempt" -gt 1 ]; then
          echo "PIA connect attempt $attempt/5: cleaning up stale state..."
          pia disconnect >/dev/null 2>&1 || true
          sleep 4
        fi

        if pia connect bangladesh --protocol wg --port-forward --dns; then
          exit 0
        fi
        echo "PIA connect attempt $attempt/5 failed."
      done

      echo "All PIA connect attempts failed; engaging kill switch (fail-closed)."
      ${pia-ks}/bin/pia-ks on
      exit 1
    '';
  };

  # Symlink /run/secrets/pia -> /etc/nixos/pia-credentials so 'pia' CLI finds it by default
  systemd.tmpfiles.rules = [
    "d /run/secrets 0755 root root -"
    "L+ /run/secrets/pia - - - - /etc/nixos/pia-credentials"
  ];

  environment.systemPackages = with pkgs; [
    pia-ks
    libnotify
  ];
}
