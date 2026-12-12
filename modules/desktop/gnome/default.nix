{ pkgs, ... }:

{
  services = {
    xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
      };
    };
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
  };

  environment.systemPackages = with pkgs; [
    gnome-extension-manager
    gnomeExtensions.tiling-shell
    gnomeExtensions.appindicator
    gnomeExtensions.executor
  ];

  #Optional: force Qt apps (e.g. qBittorrent) to match GNOME Adwaita Dark
  # qt = {
  #   # NOTE: for gnome only
  #   enable = true;
  #   platformTheme = "gnome";
  #   style = "adwaita-dark"; # or "adwaita" for light mode
  # };
}
