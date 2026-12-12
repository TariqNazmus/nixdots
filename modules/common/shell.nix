{
  config,
  lib,
  pkgs,
  ...
}:

let
  zellijConfig = pkgs.writeText "config.kdl" ''
    theme "midnight-quasar"
    default_layout "default"   // Tabs on top, keybinding hints at the bottom
    simplified_ui false        // Keep powerline arrows
    pane_frames false
    show_startup_tips false
    copy_on_select true

    themes {
      midnight-quasar {
        text_unselected {
          base 197 195 220     // #c5c3dc soft text
          background 26 24 40  // #1a1828 deep bar background
          emphasis_0 223 155 154 // #df9b9a dusty rose
          emphasis_1 136 191 208 // #88bfd0 calm foam
          emphasis_2 126 179 166 // #7eb3a6 muted sage
          emphasis_3 183 158 224 // #b79ee0 velvet iris
        }
        text_selected {
          base 214 212 235     // #d6d4eb
          background 40 37 58  // #28253a
          emphasis_0 223 155 154
          emphasis_1 136 191 208
          emphasis_2 126 179 166
          emphasis_3 183 158 224
        }
        ribbon_selected {
          base 17 16 26        // #11101a dark text on active tab
          background 136 191 208 // #88bfd0 calm foam active tab fill
          emphasis_0 224 108 136 // #e06c88
          emphasis_1 232 184 120 // #e8b878
          emphasis_2 183 158 224 // #b79ee0
          emphasis_3 74 143 170  // #4a8faa
        }
        ribbon_unselected {
          base 197 195 220     // #c5c3dc soft text on '+' and inactive tabs
          background 40 37 58  // #28253a dark slate pills (replaces glaring white)
          emphasis_0 223 155 154 // #df9b9a dusty rose shortcut keys (g, p, t, ...)
          emphasis_1 214 212 235
          emphasis_2 136 191 208
          emphasis_3 183 158 224
        }
        table_title {
          base 136 191 208
          background 0
          emphasis_0 223 155 154
          emphasis_1 136 191 208
          emphasis_2 126 179 166
          emphasis_3 183 158 224
        }
        table_cell_selected {
          base 214 212 235
          background 56 52 80  // #383450
          emphasis_0 223 155 154
          emphasis_1 136 191 208
          emphasis_2 126 179 166
          emphasis_3 183 158 224
        }
        table_cell_unselected {
          base 197 195 220
          background 26 24 40
          emphasis_0 223 155 154
          emphasis_1 136 191 208
          emphasis_2 126 179 166
          emphasis_3 183 158 224
        }
        list_selected {
          base 214 212 235
          background 56 52 80
          emphasis_0 223 155 154
          emphasis_1 136 191 208
          emphasis_2 126 179 166
          emphasis_3 183 158 224
        }
        list_unselected {
          base 197 195 220
          background 26 24 40
          emphasis_0 223 155 154
          emphasis_1 136 191 208
          emphasis_2 126 179 166
          emphasis_3 183 158 224
        }
        frame_selected {
          base 136 191 208
          background 0
          emphasis_0 223 155 154
          emphasis_1 136 191 208
          emphasis_2 183 158 224
          emphasis_3 0
        }
        frame_highlight {
          base 183 158 224
          background 0
          emphasis_0 223 155 154
          emphasis_1 183 158 224
          emphasis_2 183 158 224
          emphasis_3 183 158 224
        }
        frame_unselected {
          base 106 103 133     // #6a6785 muted inactive frame
          background 0
          emphasis_0 223 155 154
          emphasis_1 136 191 208
          emphasis_2 126 179 166
          emphasis_3 0
        }
        exit_code_success {
          base 126 179 166
          background 0
          emphasis_0 136 191 208
          emphasis_1 26 24 40
          emphasis_2 183 158 224
          emphasis_3 74 143 170
        }
        exit_code_error {
          base 224 108 136
          background 0
          emphasis_0 232 184 120
          emphasis_1 0
          emphasis_2 0
          emphasis_3 0
        }
        multiplayer_user_colors {
          player_1 183 158 224
          player_2 136 191 208
          player_3 126 179 166
          player_4 232 184 120
          player_5 223 155 154
          player_6 74 143 170
          player_7 224 108 136
          player_8 106 103 133
          player_9 197 195 220
          player_10 214 212 235
        }
      }
    }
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
      function fish_greeting
        # Redirecting stdin stops fastfetch from issuing interactive terminal escape queries
        if not set -q IN_NIX_SHELL; and test "$COLUMNS" -ge 92 -a "$LINES" -ge 24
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
    "d /home/sadat/.config/zellij 0755 sadat users -"
    "L+ /home/sadat/.config/zellij/config.kdl - - - - ${zellijConfig}"
  ];
}
