{ inputs, ... }:
{
  imports = [ inputs.chibitoss.nixosModules.chibitoss-wm ];

  services.chibitoss.wm = {
    enable = true;
    user = "sadat";
  };
  #NOTE: (When modules/desktop/hyprland/ lands later, add source = ~/.config/hypr/chibitoss.conf to your Hyprland config.)
}
