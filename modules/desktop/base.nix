{ ... }:

{
  networking.networkmanager.enable = true;
  users.users."sadat".extraGroups = [ "networkmanager" ];

  security.rtkit.enable = true;

  services = {
    printing.enable = true;
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  # Force Electron/Chrome apps to use native Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Desktop-only Git keyring helper (kept out of headless modules/common/git.nix)
  programs.git.config.credential.helper = "libsecret";
}
