{
  config,
  lib,
  pkgs,
  ...
}:

let
  zellijConfig = pkgs.writeText "config.kdl" ''
    theme "catppuccin-mocha-dark" // Catppuccin Mocha with dark unselected pills
    default_layout "default"      // Tabs on top, keybinding hints at the bottom
    simplified_ui false           // Keep powerline arrows
    pane_frames false
    show_startup_tips false
    copy_on_select true

    themes {
      catppuccin-mocha-dark {
        text_unselected {
          base 205 214 244        // Text (#cdd6f4)
          background 24 24 37     // Mantle (#181825) bar fill
          emphasis_0 250 179 135  // Peach
          emphasis_1 137 220 235  // Sky
          emphasis_2 166 227 161  // Green
          emphasis_3 245 194 231  // Pink
        }
        text_selected {
          base 205 214 244
          background 69 71 90     // Surface1 (#45475a)
          emphasis_0 250 179 135
          emphasis_1 137 220 235
          emphasis_2 166 227 161
          emphasis_3 245 194 231
        }
        ribbon_selected {
          base 24 24 37           // Dark text on active tab
          background 166 227 161  // Mocha Green active tab
          emphasis_0 243 139 168  // Red
          emphasis_1 250 179 135  // Peach
          emphasis_2 245 194 231  // Pink
          emphasis_3 137 180 250  // Blue
        }
        ribbon_unselected {
          base 205 214 244        // Soft text on '+' and inactive tabs
          background 49 50 68     // Surface0 (#313244) replaces glaring white
          emphasis_0 243 139 168  // Mocha Red shortcut keys (g, p, t, ...)
          emphasis_1 205 214 244
          emphasis_2 137 180 250
          emphasis_3 245 194 231
        }
        table_title {
          base 166 227 161
          background 0
          emphasis_0 250 179 135
          emphasis_1 137 220 235
          emphasis_2 166 227 161
          emphasis_3 245 194 231
        }
        table_cell_selected {
          base 205 214 244
          background 69 71 90
          emphasis_0 250 179 135
          emphasis_1 137 220 235
          emphasis_2 166 227 161
          emphasis_3 245 194 231
        }
        table_cell_unselected {
          base 205 214 244
          background 24 24 37
          emphasis_0 250 179 135
          emphasis_1 137 220 235
          emphasis_2 166 227 161
          emphasis_3 245 194 231
        }
        list_selected {
          base 205 214 244
          background 69 71 90
          emphasis_0 250 179 135
          emphasis_1 137 220 235
          emphasis_2 166 227 161
          emphasis_3 245 194 231
        }
        list_unselected {
          base 205 214 244
          background 24 24 37
          emphasis_0 250 179 135
          emphasis_1 137 220 235
          emphasis_2 166 227 161
          emphasis_3 245 194 231
        }
        frame_selected {
          base 166 227 161
          background 0
          emphasis_0 250 179 135
          emphasis_1 137 220 235
          emphasis_2 245 194 231
          emphasis_3 0
        }
        frame_highlight {
          base 250 179 135
          background 0
          emphasis_0 245 194 231
          emphasis_1 250 179 135
          emphasis_2 250 179 135
          emphasis_3 250 179 135
        }
        frame_unselected {
          base 88 91 112          // Surface2 (#585b70)
          background 0
          emphasis_0 250 179 135
          emphasis_1 137 220 235
          emphasis_2 166 227 161
          emphasis_3 0
        }
        exit_code_success {
          base 166 227 161
          background 0
          emphasis_0 137 220 235
          emphasis_1 24 24 37
          emphasis_2 245 194 231
          emphasis_3 137 180 250
        }
        exit_code_error {
          base 243 139 168
          background 0
          emphasis_0 249 226 175
          emphasis_1 0
          emphasis_2 0
          emphasis_3 0
        }
        multiplayer_user_colors {
          player_1 245 194 231
          player_2 137 180 250
          player_3 166 227 161
          player_4 249 226 175
          player_5 250 179 135
          player_6 148 226 213
          player_7 243 139 168
          player_8 203 166 247
          player_9 137 220 235
          player_10 180 190 254
        }
      }
    }
  '';
  processComposeTheme = pkgs.writeText "theme.yaml" ''
    style:
      name: Custom Style
      body:
        fgColor: "#c5c3dc"
        bgColor: "default"           # Inherit WezTerm #11101a background
        secondaryTextColor: "#88bfd0"
        tertiaryTextColor: "#b79ee0"
        borderColor: "#403d52"
      stat_table:
        keyFgColor: "#e8b878"
        valueFgColor: "#c5c3dc"
        logoColor: "#e06c88"
      proc_table:
        fgColor: "#c5c3dc"
        fgWarning: "#e8b878"
        fgPending: "#6a6785"
        fgCompleted: "#7eb3a6"
        fgError: "#e06c88"
        headerFgColor: "#88bfd0"
      help:
        fgColor: "#908caa"
        keyColor: "#e8b878"
        hlColor: "#88bfd0"
        categoryFgColor: "#b79ee0"
      dialog:
        fgColor: "#e0def4"           # Crisp light text inside Ctrl+C quit modal
        bgColor: "#1a1828"           # Dark surface (replaces glaring ANSI blue)
        contrastBgColor: "#28253a"
        attentionBgColor: "#28253a"  # Dark warning dialog fill
        buttonFgColor: "#11101a"
        buttonBgColor: "#88bfd0"
        buttonFocusFgColor: "#11101a"
        buttonFocusBgColor: "#e8b878"
        labelFgColor: "#e8b878"
        fieldFgColor: "#e0def4"
        fieldBgColor: "#28253a"
  '';

  processComposeSettings = pkgs.writeText "settings.yaml" ''
    theme: Custom Style
  '';
in
{
  programs.fish = {
    enable = true;
    shellAliases = {
      # Drop-in eza replacements
      ls = "eza -l --icons --git --group-directories-first --time-style=long-iso";
      la = "eza -la --icons --git --group-directories-first --time-style=long-iso";
      lt = "eza --tree --level=2 --icons";
      lsize = "eza -l --icons --sort=size --reverse --group-directories-first --time-style=long-iso";
      l = "eza --grid --icons --group-directories-first";
    };
    # Expand inline on Space/Enter
    shellAbbrs = {
      lg = "lazygit";
      ld = "lazydocker";
    };
    # Auto-bootstrap Tide if unconfigured and keep devShell indicators active
    interactiveShellInit = ''
      if not set -q _tide_left_items
        tide configure --auto \
          --style=Lean \
          --prompt_colors='True color' \
          --lean_prompt_height='Two lines' \
          --prompt_connection=Disconnected \
          --prompt_spacing=Compact \
          --icons='Many icons' \
          --transient=No
      end

      # Ensure Tide always displays nix-shell, direnv
      set -l desired_right status cmd_duration context jobs direnv nix_shell
      if test "$tide_right_prompt_items" != "$desired_right"; or test "$_tide_right_items" != "$desired_right"
        set -U tide_right_prompt_items $desired_right
        set -U _tide_right_items $desired_right
      end
      # Append compact clock to the right prompt without disturbing existing items
      if not contains time $tide_right_prompt_items
        set -g tide_right_prompt_items $tide_right_prompt_items time
      end
      set -g tide_time_format '󰅐 %H:%M'   # Small clock icon + 24h time (use '󰅐 %I:%M %p' for 12h)
      set -g tide_time_color 6a6785       # Muted lavender matching your MidnightQuasar palette
      function fish_greeting
        # Keep </dev/null to block terminal escape-reply leaks; 80x20 fits default panes
        if not set -q IN_NIX_SHELL; and test "$COLUMNS" -ge 80 -a "$LINES" -ge 20
          fastfetch </dev/null
        end
      end
    '';

  };

  users.users.sadat.shell = pkgs.fish;

  environment.systemPackages = with pkgs; [
    (if lib.elem "nvidia" config.services.xserver.videoDrivers then btop-cuda else btop)
    tree
    wget
    bottom
    eza
    fzf
    git
    lazygit
    ncdu
    ripgrep
    zellij
    fishPlugins.tide
  ];

  # Always overwrite Zellij config via Nix store symlink
  systemd.tmpfiles.rules = [
    "d /home/sadat/.config 0755 sadat users -"
    "d /home/sadat/.config/fish 0755 sadat users -"
    "d /home/sadat/.config/zellij 0755 sadat users -"
    "d /home/sadat/.config/process-compose 0755 sadat users -"
    "L+ /home/sadat/.config/zellij/config.kdl - - - - ${zellijConfig}"
    "L+ /home/sadat/.config/process-compose/theme.yaml - - - - ${processComposeTheme}"
    "L+ /home/sadat/.config/process-compose/settings.yaml - - - - ${processComposeSettings}"
  ];
}
