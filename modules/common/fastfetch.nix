{ pkgs, ... }:

let
  quasarAscii = pkgs.writeText "quasar-ascii.txt" ''
                   │
                · ░║░ ·
         *       ░▒▓▒░       ·
                 ▒▓█▓▒
      +         ░▒▓█▓▒░         *
             ·   ░▒▓▒░   ·
        ·  _.--==═░▒░═==--._  ·
     *  .-'░▒▓███████████▓▒░'-.
      .'░▒▓██▀     │     ▀██▓▒░'.
    ═(░▒▓██▌  ───( ● )───  ▐██▓▒░)═
      '.░▒▓██▄     │     ▄██▓▒░.'
        '-.░▒▓███████████▓▒░.-'  +
        ·  '~--==═░▒░═==--~'  ·
             ·   ░▒▓▒░   ·
      *         ░▒▓█▓▒░         +
                 ▒▓█▓▒
         ·       ░▒▓▒░       *
                · ░║░ ·
                   │
  '';

  fastfetchConfig = pkgs.writeText "config.jsonc" (
    builtins.toJSON {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";

      logo = {
        type = "file";
        source = "${quasarAscii}";
        color = {
          "1" = "blue";
        };
        padding = {
          top = 1;
          left = 1;
          right = 3;
        };
      };

      display = {
        separator = " » ";
        color = {
          separator = "bright_black";
        };
        percent = {
          type = [ "num" ];
        };
      };

      modules = [
        {
          type = "custom";
          format = "{#bright_black}╭─── {#blue}COSMIC FLEET // TELEMETRY {#bright_black}──────────────────────────────{#}";
        }
        {
          type = "title";
          key = "󰌢 NODE   ";
          keyColor = "red";
          outputColor = "red";
          format = "{#red}{user-name}@{host-name}{#}";
        }
        {
          type = "host";
          key = "󰍛 CHASSIS";
          keyColor = "cyan";
          outputColor = "cyan";
        }
        {
          type = "os";
          key = " OS     ";
          keyColor = "blue";
          outputColor = "blue";
        }
        {
          type = "kernel";
          key = " KERNEL ";
          keyColor = "magenta";
          outputColor = "magenta";
        }
        {
          type = "de";
          key = "󰕮 DE     ";
          keyColor = "green";
          outputColor = "green";
        }
        {
          type = "wm";
          key = " WM     ";
          keyColor = "green";
          outputColor = "green";
        }
        {
          type = "packages";
          key = "󰏖 PKGS   ";
          keyColor = "yellow";
          outputColor = "yellow";
        }
        {
          type = "shell";
          key = " SHELL  ";
          keyColor = "cyan";
          outputColor = "cyan";
        }
        {
          type = "terminal";
          key = "󰆍 TERM   ";
          keyColor = "blue";
          outputColor = "blue";
        }
        {
          type = "cpu";
          key = " CPU    ";
          keyColor = "red";
          outputColor = "red";
        }
        {
          type = "gpu";
          key = "󰢮 GPU    ";
          keyColor = "magenta";
          outputColor = "magenta";
        }
        {
          type = "cpuusage";
          key = "󰓅 LOAD   ";
          keyColor = "yellow";
          outputColor = "yellow";
        }
        {
          type = "memory";
          key = "󰍜 MEM    ";
          keyColor = "green";
          outputColor = "green";
        }
        {
          type = "uptime";
          key = "󰅐 UPTIME ";
          keyColor = "cyan";
          outputColor = "cyan";
        }
        {
          type = "custom";
          format = "{#bright_black}╰──────────────────────────────────────────────────────────────{#}";
        }
        {
          type = "colors";
          symbol = "circle";
          paddingLeft = 1;
          block = {
            range = [
              0
              7
            ];
          };
        }
      ];
    }
  );
in
{
  environment.systemPackages = with pkgs; [
    fastfetch
  ];

  systemd.tmpfiles.rules = [
    "d /home/sadat/.config/fastfetch 0755 sadat users -"
    "L+ /home/sadat/.config/fastfetch/config.jsonc - - - - ${fastfetchConfig}"
  ];
}
