{
  stdenvNoCC,
  src,
}:
stdenvNoCC.mkDerivation {
  pname = "sf-mono-liga-bin";
  version = "dev";
  inherit src;
  dontConfigure = true;
  installPhase = ''
    mkdir -p $out/share/fonts/opentype
    cp -R $src/*.otf $out/share/fonts/opentype/
  '';
}
