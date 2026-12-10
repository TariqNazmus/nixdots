{ pkgs, ... }:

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

  environment = {
    # Force Electron/Chrome apps to use native Wayland
    sessionVariables.NIXOS_OZONE_WL = "1";
    # Safe automount defaults for removable drives (flush is vfat-only; exfat uses remount-ro)
    etc."udisks2/mount_options.conf".text = ''
      [defaults]
      vfat_defaults=uid=$UID,gid=$GID,shortname=mixed,utf8=1,showexec,flush
      exfat_allow=uid=$UID,gid=$GID,dmask,errors,fmask,iocharset,namecase,umask
      exfat_defaults=uid=$UID,gid=$GID,iocharset=utf8,errors=remount-ro
    '';
  };
  # Desktop-only Git keyring helper (kept out of headless modules/common/git.nix)
  programs.git.config.credential.helper = "libsecret";

  # Filesystem check/repair tools for removable SD cards and external HDDs
  environment.systemPackages = with pkgs; [
    exfatprogs
    dosfstools
    ntfs3g
  ];
}
