{entropia, ...}: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.home.kitty;

  fallbackTheme = ''
    background #000000
    foreground #f2f4f8
    cursor #f2f4f8
    cursor_text_color #000000
    selection_background #525252
    selection_foreground #000000
    color0 #262626
    color1 #ff7eb6
    color2 #42be65
    color3 #82cfff
    color4 #be95ff
    color5 #ee5396
    color6 #33b1ff
    color7 #f2f4f8
    color8 #525252
    color9 #ff7eb6
    color10 #42be65
    color11 #82cfff
    color12 #be95ff
    color13 #ee5396
    color14 #33b1ff
    color15 #ffffff
  '';
in {
  imports = [
    entropia.homeManagerModules.kitty
  ];

  options.home.kitty = {
    enable = lib.mkEnableOption "kitty config management";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.kitty];
    home.file."${config.home.homeDirectory}/.config/kitty/colors.conf".text = fallbackTheme;
  };
}
