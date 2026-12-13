{
  inputs,
  npins,
  ...
}: final: prev:
(import ../packages/local.nix {
  pkgs = final;
  inherit npins;
})
// {
  winxp-cursors = inputs.winxp-cursors.packages.${prev.stdenv.hostPlatform.system}.default;

  hyprland = inputs.hyprland.packages.${prev.stdenv.hostPlatform.system}.hyprland;
  xdg-desktop-portal-hyprland = inputs.hyprland.packages.${prev.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;

  # Temporary workaround for NixOS/nixpkgs#587050 until 6199c76f81 hits nixos-unstable
  discord = prev.discord.override {
    unwrappedDiscord = prev.discord.unwrappedDiscord.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or []) ++ [final.jq];
      postInstall =
        (old.postInstall or "")
        + ''
          for app in $out/opt/*/; do
            jq --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$app/resources/build_info.json" > build_info.json
            install -m444 build_info.json "$app/resources/build_info.json"
          done
        '';
    });
  };
}
