{
  inputs,
  pkgs,
  ...
}:

let
  # WARN: scoped strictly to Antigravity until nixdots moves to nixos-26.11+
  pkgsUnstable = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };
in
{
  environment.systemPackages = [
    pkgsUnstable.antigravity-cli # Terminal agent TUI (`agy`)
    pkgsUnstable.antigravity-fhs # Desktop IDE (FHS-wrapped for extensions)
  ];
}
