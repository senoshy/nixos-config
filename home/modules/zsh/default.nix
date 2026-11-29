{entropia, ...}: {
  lib,
  config,
  ...
}: let
  cfg = config.home.zsh;
in {
  options.home.zsh.enable = lib.mkEnableOption "custom zshrc from entropia";

  config = lib.mkIf cfg.enable {
    home.file.".zshrc".source = "${entropia}/zsh/zshrc";
  };
}
