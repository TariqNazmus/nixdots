{ ... }:

{
  # Stay awake 24/7 with lid closed
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  # Cap ASUS battery charge at 60% so it acts as a long-lived mini-UPS
  systemd.services.comet-battery-charge-limit = {
    description = "Cap ASUS battery charge threshold at 60%";
    after = [ "systemd-udevd.service" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };

    script = ''
      for f in /sys/class/power_supply/BAT*/charge_control_end_threshold; do
        if [ -w "$f" ]; then
          echo 60 > "$f"
        fi
      done
    '';
  };
}
