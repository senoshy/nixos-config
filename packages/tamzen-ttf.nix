{
  stdenvNoCC,
  src,
}:
stdenvNoCC.mkDerivation {
  pname = "tamzen-ttf";
  version = "1.11.6";
  inherit src;
  dontConfigure = true;
  installPhase = ''
    mkdir -p $out/share/fonts/truetype
    cp ttf/*.ttf $out/share/fonts/truetype/
  '';
}
