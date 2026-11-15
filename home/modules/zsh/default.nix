{
  lib,
  config,
  ...
}: let
  cfg = config.home.zsh;
in {
  config = lib.mkIf cfg.enable {
    home.file.".zshrc".source = ./zshrc;
  };
}
