{ pkgs, ... }:
let
  pythonEnv = pkgs.python3.withPackages (ps: [ ps.tkinter ]);
in
{
  environment.systemPackages = [
    pkgs.f3
    pythonEnv
  ];
}
