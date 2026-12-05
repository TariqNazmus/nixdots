{ inputs, ... }:
{
  flake.nixosConfigurations = {
    quasar = inputs.nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ./quasar/configuration.nix
        (inputs.self + "/modules")
        inputs.pia.nixosModules.default
      ];
    };
  };
}
