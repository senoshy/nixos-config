{npins, ...}: {
  perSystem = {pkgs, ...}: {
    packages = import ./local.nix {inherit pkgs npins;};
  };
}
