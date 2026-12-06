{
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ../../modules/desktop/gnome
    ./hardware-configuration.nix
    ./storage.nix
  ];

  # Bootloader & Kernel
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "quasar";

  environment.systemPackages =
    let
      typstEnv = pkgs.typst.withPackages (
        ps: with ps; [
          cetz
          polylux
        ]
      );
    in
    with pkgs;
    [
      tree
      rustc
      cargo
      wget

      btop
      typstEnv
      f3
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.f3-gui
      tree-sitter # for nvim cli
      tinymist
    ];

  # qt = {
  #   # NOTE: for gnome only
  #   enable = true;
  #   platformTheme = "gnome";
  #   style = "adwaita-dark"; # or "adwaita" for light mode
  # };
  system.stateVersion = "26.05";
}
