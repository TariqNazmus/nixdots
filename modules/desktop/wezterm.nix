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
      "JetBrains Mono",
      "Symbols Nerd Font Mono",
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

  # Always overwrite WezTerm config via Nix store symlink
  systemd.tmpfiles.rules = [
    "d /home/sadat/.config/wezterm 0755 sadat users -"
    "L+ /home/sadat/.config/wezterm/wezterm.lua - - - - ${weztermConfig}"
  ];
}
