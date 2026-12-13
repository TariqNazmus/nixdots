{ pkgs, ... }:

let
  weztermConfig = pkgs.writeText "wezterm.lua" ''
    local wezterm = require("wezterm")
    local config = wezterm.config_builder()

    -- Automatically start Zellij with Fish as its shell
    config.default_prog = { "zellij", "options", "--default-shell", "fish" }

    -- Font settings
    config.font_size = 13

    config.font = wezterm.font_with_fallback({
      "JetBrainsMono Nerd Font",
      "Symbols Nerd Font Mono",
      "DejaVu Sans Mono",
    })
    -- Midnight-indigo canvas with softened whites and muted Rose/Iris/Foam accents
    config.color_schemes = {
      ['MidnightQuasar'] = {
        foreground = '#c5c3dc', -- Soft silver-lavender (cuts IPS white glare)
        background = '#11101a', -- Deep midnight-indigo (blends smoothly with transparent nvim)
        cursor_bg = '#2ee86c',  -- Keep bright green cursor
        cursor_fg = '#11101a',
        cursor_border = '#2ee86c',
        selection_bg = '#383450',
        selection_fg = '#d6d4eb',

        ansi = {
          '#28253a', -- 0: black (dark slate surface)
          '#e06c88', -- 1: red (soft rose-crimson)
          '#7eb3a6', -- 2: green (muted sage-teal)
          '#e8b878', -- 3: yellow (warm soft amber)
          '#88bfd0', -- 4: blue (calm icy foam for Quasar ASCII)
          '#b79ee0', -- 5: magenta (velvet iris)
          '#df9b9a', -- 6: cyan (dusty warm rose)
          '#c5c3dc', -- 7: white (softened silver-lavender)
        },
        brights = {
          '#6a6785', -- 8: bright black (quiet muted borders/comments)
          '#eb8aa2', -- 9: bright red
          '#98c9bc', -- 10: bright green
          '#f0ca93', -- 11: bright yellow
          '#a2d0de', -- 12: bright blue
          '#cbb7eb', -- 13: bright magenta
          '#eab3b2', -- 14: bright cyan
          '#d6d4eb', -- 15: bright white (capped below harsh pure white)
        },
      },
    }
    config.color_scheme = 'MidnightQuasar'

    -- Brief 60ms settle lets WezTerm finish XWayland geometry setup before Zellij probes cell size
    config.default_prog = { 'sh', '-c', 'sleep 0.06; exec zellij' }

    -- Layout & typography tuned for 27" 1440p
    config.enable_tab_bar = false
    config.window_decorations = 'NONE' -- Move with Super+Left-Drag, resize with Super+Right-Drag
    config.window_padding = { left = 4, right = 4, top = 4, bottom = 0 }
    config.line_height = 1.06
    config.adjust_window_size_when_changing_font_size = false
    config.enable_wayland = false -- Fix GNOME + NVIDIA window sizing, moving, and fullscreen bugs

    config.initial_cols = 115 -- Fits full fastfetch HUD without truncating long GPU/CPU rows
    config.initial_rows = 30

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
