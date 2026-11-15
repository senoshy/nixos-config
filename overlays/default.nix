{
  inputs,
  sources,
  ...
}: final: prev: {
  hyprland = inputs.hyprland.packages.${prev.stdenv.hostPlatform.system}.hyprland;

  thunar = prev.thunar.overrideAttrs (old: {
    patches = (old.patches or []) ++ [./thunar-icon-view-ellipsize.patch];
  });

  instaloader = prev.instaloader.overrideAttrs (old: {
    version = "4.15.3";
    src = sources.instaloader;
    patches = (old.patches or []) ++ [./instaloader-feed-first.patch];
  });

  vencord = prev.vencord.overrideAttrs (_: {
    version = "1.15.16";
    src = sources.vencord;
    env = {
      VENCORD_REMOTE = "Vendicated/Vencord";
      VENCORD_HASH = "1.15.16";
    };
    patches = [];
    postPatch = "";
    pnpmDeps = prev.fetchPnpmDeps {
      pname = "vencord";
      src = sources.vencord;
      pnpm = prev.pnpm_11;
      fetcherVersion = 4;
      hash = "sha256-HS8uZNepvDefjrsG3buVLFCVv7sHvazcwdpcT3EQ/78=";
    };
  });

  discord = prev.discord.override {
    withVencord = true;
    inherit (final) vencord;
    commandLineArgs = "--enable-features=AcceleratedVideoEncoder,AcceleratedVideoDecodeLinuxGL,WaylandWindowDecorations --ignore-gpu-blocklist";
  };

  intel-compute-runtime-legacy1 = prev.intel-compute-runtime-legacy1.overrideAttrs (
    old: {
      CXXFLAGS = (old.CXXFLAGS or "") + " -Wno-error=sfinae-incomplete";
    }
  );
}
