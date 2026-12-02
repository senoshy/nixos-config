{
  lib,
  stdenvNoCC,
  fetchurl,
  p7zip,
  win2xcur,
}:
stdenvNoCC.mkDerivation rec {
  pname = "windows-cursors-modern";
  version = "2.0.0";

  src = fetchurl {
    url = "https://github.com/NurudinImsirovic/windows-cursors-modern/releases/download/v${version}/windows-modern-cursors-v2.7z";
    hash = "sha256-CvN+WtMCptSo9JfXRHGb+kSVDZ/Wo+6QSy5FGMG5hYk=";
  };

  nativeBuildInputs = [
    p7zip
    win2xcur
  ];

  unpackPhase = ''
    runHook preUnpack
    7z x "$src"
    runHook postUnpack
  '';

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    srcDir="windows/cursors/windows-modern-v2/x1"

    for variant in white black; do
      outDir="build/windows-cursors-modern-$variant/cursors"
      mkdir -p "$outDir"

      win2xcur "$srcDir"/*_"$variant".cur "$srcDir"/*_"$variant".ani \
        "$srcDir"/busy.ani "$srcDir"/precision-select_default.cur \
        -o "$outDir"

      link_aliases() {
        local target="$1"
        shift
        for alias in "$@"; do
          ln -sf "$target" "$outDir/$alias"
        done
      }

      mv "$outDir/normal-select_$variant" "$outDir/default"
      link_aliases default left_ptr arrow top_left_arrow

      mv "$outDir/help-select_$variant" "$outDir/help"
      link_aliases help question_arrow whats_this left_ptr_help \
        d9ce0ab605698f320427677b458ad60b 5c6cd98b3f3ebcb1f9c7f1c204630408

      mv "$outDir/working-in-background_$variant" "$outDir/progress"
      link_aliases progress left_ptr_watch half-busy \
        08e8e1c95fe2fc01f976f1e063a24ccd 3ecb610c1bf2410f44200f48c40d3599

      mv "$outDir/busy" "$outDir/wait"
      link_aliases wait watch

      mv "$outDir/precision-select_default" "$outDir/crosshair"
      link_aliases crosshair cross tcross diamond_cross cross_reverse

      mv "$outDir/text-select_$variant" "$outDir/text"
      link_aliases text xterm ibeam vertical-text

      mv "$outDir/handwriting_$variant" "$outDir/pencil"
      link_aliases pencil draft draft_small draft_large

      mv "$outDir/unavailable_$variant" "$outDir/not-allowed"
      link_aliases not-allowed crossed_circle no-drop forbidden circle \
        03b6e0fcb3499374a867c041f52298f0

      mv "$outDir/vertical-resize_$variant" "$outDir/ns-resize"
      link_aliases ns-resize sb_v_double_arrow v_double_arrow n-resize s-resize \
        row-resize size_ver top_side bottom_side \
        00008160000006810000408080010102 2870a09082c103050810ffdffffe0204

      mv "$outDir/horizontal-resize_$variant" "$outDir/ew-resize"
      link_aliases ew-resize sb_h_double_arrow h_double_arrow e-resize w-resize \
        col-resize size_hor left_side right_side \
        028006030e0e7ebffc7f7070c0600140 14fef782d02440884392942c11205230

      mv "$outDir/diagonal-resize-1_$variant" "$outDir/nwse-resize"
      link_aliases nwse-resize bd_double_arrow nw-resize se-resize size_fdiag \
        top_left_corner bottom_right_corner c7088f0f3e6c8088236ef8e1e3e70000

      mv "$outDir/diagonal-resize-2_$variant" "$outDir/nesw-resize"
      link_aliases nesw-resize fd_double_arrow ne-resize sw-resize size_bdiag \
        top_right_corner bottom_left_corner fcf1c3c7cd4491d801f1e1c78f100000

      mv "$outDir/move_$variant" "$outDir/move"
      link_aliases move fleur all-scroll size_all grab grabbing dnd-move dnd-none \
        4498f0e0c1937ffe01fd06f973665830 9081237383d90e509aa00f00170e968f

      mv "$outDir/alternate-select_$variant" "$outDir/up-arrow"
      link_aliases up-arrow center_ptr sb_up_arrow

      mv "$outDir/link-select_$variant" "$outDir/pointer"
      link_aliases pointer hand hand1 hand2 pointing_hand \
        9d800788f1b08800ae810202380a0822 e29285e634086352946a0e7090d73106

      cat > "build/windows-cursors-modern-$variant/index.theme" <<EOF
    [Icon Theme]
    Name=Windows Modern Cursors ($variant)
    Comment=Improved Windows Aero cursors for DPI and Dark Mode
    EOF
    done

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/icons"
    cp -r build/windows-cursors-modern-white "$out/share/icons/"
    cp -r build/windows-cursors-modern-black "$out/share/icons/"
    runHook postInstall
  '';

  meta = {
    description = "Improved Windows Aero cursors for DPI and Dark Mode";
    homepage = "https://github.com/NurudinImsirovic/windows-cursors-modern";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
