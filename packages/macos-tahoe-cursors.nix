{
  stdenvNoCC,
  src,
}:
stdenvNoCC.mkDerivation {
  pname = "macos-tahoe-cursors";
  version = "1.1";
  inherit src;
  dontConfigure = true;
  dontBuild = true;
  installPhase = ''
    mkdir -p $out/share/icons
    cp -r $src $out/share/icons/MacOS-Tahoe-Cursor
  '';
}
