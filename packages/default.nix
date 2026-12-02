{
  inputs,
  npins,
  ...
}: {
  perSystem = {pkgs, ...}: {
    packages = {
      aosp-cursors = pkgs.callPackage ./aosp-cursors.nix {};
      sf-mono-liga-bin = pkgs.callPackage ./sf-mono-liga-bin.nix {src = npins.sf-mono-liga-src;};
      windows-cursors-modern = pkgs.callPackage ./windows-cursors-modern.nix {};
    };
  };
}
