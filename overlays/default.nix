{
  inputs,
  sources,
  ...
}: final: prev: {
  aosp-cursors = final.callPackage ../packages/aosp-cursors.nix {};
  windows-cursors-modern = final.callPackage ../packages/windows-cursors-modern.nix {};

  hyprland = inputs.hyprland.packages.${prev.stdenv.hostPlatform.system}.hyprland;
  xdg-desktop-portal-hyprland = inputs.hyprland.packages.${prev.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;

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
}
