# modules/terminal.nix
{ pkgs, ... }:

let
  weztermConfig = pkgs.writeText "wezterm.lua" ''
      local wezterm = require("wezterm")
      local config = wezterm.config_builder()

      -- Fix GNOME + NVIDIA window sizing, moving, and fullscreen bugs
      config.enable_wayland = false
      config.window_decorations = "TITLE | RESIZE"

      -- Automatically start Zellij with Fish as its shell
      config.default_prog = { "zellij", "options", "--default-shell", "fish" }

      -- Font & UI settings
      config.font_size = 13.5
      config.enable_tab_bar = false
      config.font = wezterm.font_with_fallback({
        "JetBrainsMono Nerd Font",
        "Fira Code",
     'JetBrains Mono', -- Your primary font
    'Symbols Nerd Font Mono', -- Fallback for missing icons
      })

      -- Theme (neapsix / Rosé Pine)
      local theme = wezterm.plugin.require("https://github.com/neapsix/wezterm").main
      config.colors = theme.colors()

      config.window_background_opacity = 1
      config.text_background_opacity = 1

      config.keys = {
        {
          key = "F11",
          action = wezterm.action.ToggleFullScreen,
        },
      }

      return config
  '';

in
{

  environment.systemPackages = with pkgs; [
    wezterm
  ];

  # Create user config files from the Nix store ONLY if they do not exist ('C')
  systemd.tmpfiles.rules = [
    "d /home/sadat/.config/wezterm 0755 sadat users -"
    "C /home/sadat/.config/wezterm/wezterm.lua 0644 sadat users - ${weztermConfig}"
  ];
}
