{ lib, ... }:

let
  entries = builtins.readDir ./.;

  validEntries = lib.filterAttrs (
    name: type:
    type == "directory" || (type == "regular" && lib.hasSuffix ".nix" name && name != "default.nix")
  ) entries;
in
{
  imports = lib.mapAttrsToList (name: _: ./. + "/${name}") validEntries;
}
