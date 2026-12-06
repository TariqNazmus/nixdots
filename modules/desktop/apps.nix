{ pkgs, ... }:

#everyday GUI applications
{
  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    google-chrome
    brave
    qbittorrent
    zathura
    libreoffice-fresh
  ];
}
