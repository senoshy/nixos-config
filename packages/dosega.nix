{
  stdenvNoCC,
  unzip,
  src,
}:
stdenvNoCC.mkDerivation {
  pname = "dosega";
  version = "20150901";
  inherit src;
  nativeBuildInputs = [unzip];
  dontConfigure = true;
  dontUnpack = true;
  installPhase = ''
    mkdir -p $out/share/fonts/truetype
    unzip -j $src DOSEGA.ttf -d $out/share/fonts/truetype
  '';
}
