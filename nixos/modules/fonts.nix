_: {
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.fonts.preset;
in {
  options.fonts.preset.enable = lib.mkEnableOption "system fonts preset";

  config = lib.mkIf cfg.enable {
    fonts.packages = with pkgs; [
      # Used by kitty, entropia-shell, and Firefox monospace/UI
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      # Used by entropia-shell icons
      material-symbols
      # Used by GTK / system sans-serif
      inter
      # Used by Firefox proportional/serif
      open-sans
      dejavu_fonts
      # Fallbacks (general, CJK, emoji)
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];

    # Grayscale antialiasing with light hinting looks closer to macOS than
    # RGB subpixel rendering, which fringes on low-DPI panels.
    fonts.fontconfig = {
      antialias = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel = {
        rgba = "none";
        lcdfilter = "none";
      };
      defaultFonts.sansSerif = ["Inter"];
    };
  };
}
