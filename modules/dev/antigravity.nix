{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    antigravity-cli # Terminal agent TUI (`agy`)
    antigravity-ide-fhs # Desktop IDE (FHS-wrapped for extensions)
  ];
}
