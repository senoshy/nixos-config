{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.programs.zsh;
in {
  config = lib.mkIf cfg.enable {
    programs.zsh.promptInit = "";
    users.defaultUserShell = pkgs.zsh;
  };
}
