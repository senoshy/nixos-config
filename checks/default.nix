{self, ...}: {
  perSystem = {pkgs, ...}: let
    callPackage = pkgs.lib.callPackageWith (pkgs // {inherit self;});
  in {
    checks = {
      alejandra = callPackage ./alejandra.nix {};
      statix = callPackage ./statix.nix {};
    };
  };
}
