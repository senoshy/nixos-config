{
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
      geist-font
      ibm-plex
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      material-symbols
      inter
      sf-mono-liga-bin
      open-sans
      dejavu_fonts
      liberation_ttf
      gyre-fonts
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];

    fonts.fontconfig = {
      antialias = true;
      useEmbeddedBitmaps = false;
      hinting = {
        enable = true;
        autohint = false;
        style = "slight";
      };
      subpixel = {
        rgba = "rgb";
        lcdfilter = "default";
      };
      defaultFonts = {
        sansSerif = ["Inter" "Noto Sans"];
        serif = ["Noto Serif" "DejaVu Serif"];
        monospace = ["IBM Plex Mono" "DejaVu Sans Mono"];
        emoji = ["Noto Color Emoji"];
      };
      localConf = ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          <alias>
            <family>Segoe UI</family>
            <prefer><family>Inter</family></prefer>
          </alias>
          <alias>
            <family>-apple-system</family>
            <prefer><family>Inter</family></prefer>
          </alias>
          <alias>
            <family>BlinkMacSystemFont</family>
            <prefer><family>Inter</family></prefer>
          </alias>
          <alias>
            <family>San Francisco</family>
            <prefer><family>Inter</family></prefer>
          </alias>
          <alias>
            <family>SF Pro Text</family>
            <prefer><family>Inter</family></prefer>
          </alias>
          <alias>
            <family>SF Pro Display</family>
            <prefer><family>Inter</family></prefer>
          </alias>
        </fontconfig>
      '';
    };
  };
}
