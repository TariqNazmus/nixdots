{
  description = "Sadat's NixOS Flake (flake-parts)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    flake-parts.url = "github:hercules-ci/flake-parts";

    # Add the PIA flake input, locking it to nixpkgs
    pia.url = "github:mrehanabbasi/pia.nix";
    pia.inputs.nixpkgs.follows = "nixpkgs";

    # Non-flake source input for f3-gui
    f3-gui = {
      url = "github:dantavares/f3-gui";
      flake = false;
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      imports = [
        ./hosts/flake-module.nix
        ./templates/flake-module.nix
      ];

      perSystem =
        { pkgs, ... }:
        let
          pythonEnv = pkgs.python3.withPackages (ps: [ ps.tkinter ]);
        in
        {
          packages.f3-gui = pkgs.stdenv.mkDerivation {
            pname = "f3-gui";
            version = "unstable";
            src = inputs.f3-gui;

            nativeBuildInputs = [ pkgs.makeWrapper ];
            buildInputs = [
              pkgs.f3
              pythonEnv
            ];

            installPhase = ''
              mkdir -p $out/bin $out/share/f3-gui $out/share/applications $out/share/icons/hicolor/scalable/apps

              cp f3_gui.py $out/share/f3-gui/
              cp io.github.dantavares.f3-gui.svg $out/share/icons/hicolor/scalable/apps/
              cp io.github.dantavares.f3-gui.desktop $out/share/applications/
              substituteInPlace $out/share/applications/io.github.dantavares.f3-gui.desktop \
                --replace-warn "Exec=f3-gui-wrapper" "Exec=$out/bin/f3-gui" \
                --replace-warn "Exec=f3-gui" "Exec=$out/bin/f3-gui"

              makeWrapper ${pythonEnv}/bin/python3 $out/bin/f3-gui \
                --add-flags "$out/share/f3-gui/f3_gui.py" \
                --prefix PATH : ${
                  pkgs.lib.makeBinPath [
                    pkgs.f3
                    pkgs.util-linux
                  ]
                }
            '';
          };
        };
    };
}
