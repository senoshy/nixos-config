{nvim-config, ...}: {
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.home.dev;
in {
  options.home.dev = {
    enable = lib.mkEnableOption "dev tools (nvim)";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      nvim-config.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
