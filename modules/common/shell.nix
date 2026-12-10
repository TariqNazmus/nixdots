{
  config,
  lib,
  pkgs,
  ...
}:

let
  zellijConfig = pkgs.writeText "config.kdl" ''
    default_shell "fish"
    show_startup_tips false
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
        if not set -q IN_NIX_SHELL; and test "$COLUMNS" -ge 80 -a "$LINES" -ge 20
          fastfetch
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
