{ pkgs, ... }:

let
  typstEnv = pkgs.typst.withPackages (
    ps: with ps; [
      cetz
      polylux
    ]
  );
in
{
  imports = [
    ./neovim.nix
  ];

  programs = {
    # Auto-load project flake devShells on `cd`
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    # Dynamic libraries so Python (uv/pip/venv) C-extensions & Node binaries run natively
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc
        zlib
        zstd
        openssl
        curl
        glib
        libxml2
        libffi
        sqlite
      ];
    };
  };

  # Docker Engine (GPU-agnostic; NVIDIA container toolkit lives in drivers.nix)
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
    autoPrune.enable = true;
  };
  users.users."sadat".extraGroups = [ "docker" ];

  # Baseline dev CLI tools, toolchains & TUI managers
  environment.systemPackages = with pkgs; [
    uv # Fast Python package & virtualenv manager
    pnpm # Fast Node.js package manager
    bun # JS runtime & bundler
    rustc
    cargo
    typstEnv
    tinymist
    docker-compose # Multi-container runner
    lazydocker # Terminal UI for Docker (pairs with lazygit)
    (symlinkJoin {
      name = "dbvisualizer";
      paths = [ dbvisualizer ];
      nativeBuildInputs = [ makeWrapper ];
      postBuild = ''
        rm -f $out/bin/dbvis
        makeWrapper ${dbvisualizer}/bin/.dbvis-wrapped $out/bin/dbvis \
          --set INSTALL4J_JAVA_HOME "${jdk21}"
      '';
    }) # NOTE: requires Unfree
  ];
}
