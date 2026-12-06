{ inputs, ... }:

let
  mkHost =
    {
      hostName,
      system ? "x86_64-linux",
    }:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        {
          nixpkgs.hostPlatform = system;
          networking.hostName = inputs.nixpkgs.lib.mkDefault hostName;
        }
        ./${hostName}
        (inputs.self + "/modules/common")
      ];
    };
in
{
  flake.nixosConfigurations = {
    quasar = mkHost { hostName = "quasar"; };
    # comet  = mkHost { hostName = "comet"; };
    # pulsar = mkHost { hostName = "pulsar"; system = "aarch64-linux"; };
    # nebula = mkHost { hostName = "nebula"; };
  };
}
