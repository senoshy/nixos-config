{
  self,
  nixpkgs,
  ...
}: {
  config,
  pkgs,
  lib,
  ...
}: {
  options.nix.flakes.enable = lib.mkEnableOption "nix flakes";

  config = lib.mkIf config.nix.flakes.enable {
    nix.settings.experimental-features = ["nix-command" "flakes"];
    nix.settings.flake-registry = pkgs.writeTextFile {
      name = "flake-registry.json";
      text = builtins.toJSON {
        version = 2;
        flakes = [
          {
            from = {
              id = "self";
              type = "indirect";
            };
            exact = true;
            to = {
              type = "path";
              path = self;
              inherit (self) narHash lastModified;
            };
          }
          {
            from = {
              id = "nixpkgs";
              type = "indirect";
            };
            exact = true;
            to = {
              type = "path";
              path = nixpkgs;
              inherit (nixpkgs) narHash lastModified rev;
            };
          }
        ];
      };
    };
    nix.registry = lib.mkForce {};
  };
}
