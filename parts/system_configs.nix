{
  self,
  inputs,
  config,
  lib,
  npins,
  ...
}: let
  cfg = config.senoshy.nixosConfigurations;

  configs = builtins.mapAttrs (_: config: config.finalSystem) cfg;

  packages = builtins.attrValues (builtins.mapAttrs (_: config: config.packageModule) cfg);
in {
  options = {
    senoshy.nixosConfigurations = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule ({
        name,
        config,
        ...
      }: {
        options = {
          nixpkgs = lib.mkOption {
            type = lib.types.unspecified;
            default = inputs.nixpkgs;
          };
          system = lib.mkOption {type = lib.types.enum ["x86_64-linux" "aarch64-linux"];};

          modules = lib.mkOption {
            type = lib.types.listOf lib.types.unspecified;
            default = [];
          };

          entryPoint = lib.mkOption {
            type = lib.types.unspecified;
            readOnly = true;
          };

          overlays = lib.mkOption {
            type = lib.types.listOf lib.types.unspecified;
            default = [self.overlays.default];
          };

          finalModules = lib.mkOption {
            type = lib.types.listOf lib.types.unspecified;
            readOnly = true;
          };

          configFolder = lib.mkOption {
            type = lib.types.str;
            readOnly = true;
          };

          bootloader = lib.mkOption {
            type = lib.types.str;
            readOnly = true;
          };

          hardware = lib.mkOption {
            type = lib.types.str;
            readOnly = true;
          };

          disko = lib.mkOption {
            type = lib.types.str;
            readOnly = true;
          };

          finalSystem = lib.mkOption {
            type = lib.types.unspecified;
            readOnly = true;
          };

          packageName = lib.mkOption {
            type = lib.types.str;
            readOnly = true;
          };

          finalPackage = lib.mkOption {
            type = lib.types.package;
            readOnly = true;
          };

          packageModule = lib.mkOption {
            type = lib.types.unspecified;
            readOnly = true;
          };
        };

        config = {
          configFolder = "${self}/nixos/configurations";
          entryPoint = import "${config.configFolder}/${name}.nix" (inputs // {inherit self;});
          bootloader = "${config.configFolder}/bootloader/${name}.nix";
          hardware = "${config.configFolder}/hardware/${name}.nix";
          disko = "${config.configFolder}/disko/${name}.nix";

          finalModules =
            [
              {boot.tmp.cleanOnBoot = true;}
              {networking.hostName = name;}
              {nix.flakes.enable = true;}
              {system.configurationRevision = self.rev or "${self.dirtyRev or "unknown"}-dirty";}
              {documentation.man.enable = true;}
              {documentation.man.cache.enable = false;}
              {nixpkgs.overlays = config.overlays;}
              {nixpkgs.hostPlatform.system = config.system;}
              {programs.command-not-found.enable = true;}
              inputs.programsdb.nixosModules.programs-sqlite
              inputs.qylock.nixosModules.default
              inputs.sops-nix.nixosModules.sops
              inputs.disko.nixosModules.disko
            ]
            ++ config.modules
            ++ builtins.attrValues {
              inherit (config) entryPoint bootloader hardware disko;
            }
            ++ builtins.attrValues self.nixosModules
            ++ builtins.attrValues self.mixedModules;

          packageName = "nixos/config/${name}";
          finalPackage = config.finalSystem.config.system.build.toplevel;

          packageModule = {${config.system}.${config.packageName} = config.finalPackage;};

          finalSystem = config.nixpkgs.lib.nixosSystem {
            modules = config.finalModules;
            specialArgs = inputs // {inherit self npins;};
          };
        };
      }));
    };
  };

  config.flake.nixosConfigurations = configs;
  config.flake.packages = lib.mkMerge packages;
}
