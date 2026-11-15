{
  inputs,
  npins,
  ...
}: {
  perSystem = {pkgs, ...}: {
    packages = {
      sf-mono-liga-bin = pkgs.callPackage ./sf-mono-liga-bin.nix {src = npins.sf-mono-liga-src;};
      macos-tahoe-cursors = pkgs.callPackage ./macos-tahoe-cursors.nix {src = npins.macos-tahoe-cursors;};
      tamzen-ttf = pkgs.callPackage ./tamzen-ttf.nix {src = npins.tamzen-ttf;};
      dosega = pkgs.callPackage ./dosega.nix {src = npins.dosega;};
    };
  };
}
