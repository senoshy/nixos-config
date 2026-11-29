_: {
  config,
  lib,
  ...
}: let
  inherit (lib) mkAfter mkDefault;
  kibibyte = 1024;
  mibibyte = 1024 * kibibyte;
  gibibyte = 1024 * mibibyte;
in {
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    auto-optimise-store = mkDefault false;
    # nixpkgs already defines trusted-users = [ "root" ], so mkDefault here is
    # silently dropped; append @wheel instead so members can pass cache options
    # to the daemon (needed for the hyprland.cachix.org substituter below).
    trusted-users = mkAfter ["@wheel"];
    min-free = mkDefault (2 * gibibyte);
    max-free = mkDefault (10 * gibibyte);
    max-jobs = mkDefault 2;
    cores = mkDefault 4;

    extra-substituters = ["https://hyprland.cachix.org"];
    extra-trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
    ];
  };

  nix.daemonCPUSchedPolicy = "batch";
  nix.daemonIOSchedClass = "idle";
  nix.daemonIOSchedPriority = 7;

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 30d --keep 5";
    };
  };

  nix.optimise = {
    automatic = true;
    dates = "weekly";
  };
}
