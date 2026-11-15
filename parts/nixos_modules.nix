{
  self,
  inputs,
  config,
  lib,
  ...
}: let
  cfg = config.senoshy.nixosModules;

  inherit (import ./module_helpers.nix lib inputs) submodule;

  modules = builtins.mapAttrs (_: config: config.wrappedModule) cfg;
in {
  options = {
    senoshy.nixosModules = lib.mkOption {
      type = lib.types.attrsOf submodule;
    };
  };

  config.flake.nixosModules = modules;
}
