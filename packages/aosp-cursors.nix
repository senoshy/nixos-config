{
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation rec {
  pname = "aosp-cursors";
  version = "1.3.1";

  src = fetchurl {
    url = "https://github.com/Tech-Tac/aosp-cursors/releases/download/${version}/aosp-cursors-linux-${version}.tar.xz";
    hash = "sha256-0nHSviCm16wTdH5NkiSijdv34sH6sugFzfA73gWgo64=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/icons/aosp-cursors
    cp -r . $out/share/icons/aosp-cursors
    runHook postInstall
  '';
}
