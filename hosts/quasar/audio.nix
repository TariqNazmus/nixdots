{ pkgs, ... }:

{
  # Persist Realtek ALC897 front-mic ALSA gain by PCI ID (0000:00:1f.3)
  # instead of hardcoded card index, avoiding front-panel EMI clipping.
  systemd.services.quasar-alsa-mic-gain = {
    description = "Set Realtek ALC897 front mic ALSA gain on quasar";
    after = [
      "sound.target"
      "alsa-restore.service"
    ];
    wants = [ "sound.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };

    script = ''
      set -euo pipefail

      CARD_DIR=$(echo /sys/bus/pci/devices/0000:00:1f.3/sound/card*)
      if [ ! -d "$CARD_DIR" ]; then
        echo "ALC897 sound card not found at /sys/bus/pci/devices/0000:00:1f.3/sound" >&2
        exit 1
      fi

      CARD_NUM="''${CARD_DIR##*card}"
      ${pkgs.alsa-utils}/bin/amixer -c "$CARD_NUM" sset 'Front Mic Boost' 0
      ${pkgs.alsa-utils}/bin/amixer -c "$CARD_NUM" sset 'Capture' 70%
    '';
  };

  # System-wide PipeWire RNNoise virtual mic (PipeWire 1.6.3+ requires
  # extraLadspaPackages + plugin name rather than an absolute /nix/store path).
  services.pipewire = {
    extraLadspaPackages = [ pkgs.rnnoise-plugin ];

    extraConfig.pipewire."99-input-denoising" = {
      "context.modules" = [
        {
          name = "libpipewire-module-filter-chain";
          args = {
            "node.description" = "Noise Canceling Source";
            "media.name" = "Noise Canceling Source";
            "filter.graph" = {
              nodes = [
                {
                  type = "ladspa";
                  name = "rnnoise";
                  plugin = "librnnoise_ladspa";
                  label = "noise_suppressor_mono";
                  control = {
                    "VAD Threshold (%)" = 50.0;
                    "VAD Grace Period (ms)" = 200;
                    "Retroactive VAD Grace (ms)" = 0;
                  };
                }
              ];
            };
            "capture.props" = {
              "node.name" = "capture.rnnoise_source";
              "node.passive" = true;
              "audio.rate" = 48000;
              "target.object" = "alsa_input.pci-0000_00_1f.3.analog-stereo";
            };
            "playback.props" = {
              "node.name" = "rnnoise_source";
              "media.class" = "Audio/Source";
              "audio.rate" = 48000;
              "priority.session" = 2500;
              "priority.driver" = 2500;
            };
          };
        }
      ];
    };
  };
}
