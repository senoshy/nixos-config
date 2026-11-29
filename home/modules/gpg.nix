_: {
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.home.gpg;
in {
  options.home.gpg = {
    enable = lib.mkEnableOption "gpg and gpg-agent";
  };

  config = lib.mkIf cfg.enable {
    programs.gpg.enable = true;

    services.gpg-agent = {
      enable = true;
      enableZshIntegration = true;

      pinentry.package = lib.mkDefault pkgs.pinentry-qt;

      defaultCacheTtl = lib.mkDefault 7200;
      maxCacheTtl = lib.mkDefault 28800;
    };
  };
}
