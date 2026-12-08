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
    config.font_size = 13
    config.enable_tab_bar = false
    config.font = wezterm.font_with_fallback({
      "JetBrainsMono Nerd Font",
      "Symbols Nerd Font Mono",
    })

    -- Custom color scheme based on Rosé Pine Moon (Gogh) raw values
    config.color_schemes = {
      ["Rose Pine Moon Custom"] = {
        foreground = "#e0def4",
        background = "#232136",

        cursor_bg = "#47FF9C",
        cursor_border = "#47FF9C",
        cursor_fg = "#232136",

        selection_bg = "#56526e",
        selection_fg = "#e0def4",

        ansi = {
          "#6e6a86", -- black (lifted from #393552 for readable dark text)
          "#eb6f92", -- red (love)
          "#3e8fb0", -- green (pine)
          "#f6c177", -- yellow (gold)
          "#9ccfd8", -- blue (foam)
          "#c4a7e7", -- magenta (iris)
          "#ea9a97", -- cyan (rose)
          "#e0def4", -- white (text)
        },

        brights = {
          "#908caa", -- bright black (lifted to Subtle for Fish/Neovim shadow text)
          "#eb6f92", -- bright red
          "#3e8fb0", -- bright green
          "#f6c177", -- bright yellow
          "#9ccfd8", -- bright blue
          "#c4a7e7", -- bright magenta
          "#ea9a97", -- bright cyan
          "#e0def4", -- bright white
        },
      },
    }
    config.color_scheme = "Rose Pine Moon Custom"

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
