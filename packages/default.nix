{
  inputs,
  npins,
  ...
}: {
  perSystem = {pkgs, ...}: {
    packages = {
      sf-mono-liga-bin = pkgs.callPackage ./sf-mono-liga-bin.nix {src = npins.sf-mono-liga-src;};
    };
  };
}
