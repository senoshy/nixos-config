{entropia, ...}: {
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.home.entropia;
  gtk3Css = "${config.home.homeDirectory}/.local/state/entropia/theme/config/gtk-3.0/gtk.css";
  gtk4Css = "${config.home.homeDirectory}/.local/state/entropia/theme/config/gtk-4.0/gtk.css";
in {
  imports = [
    entropia.homeManagerModules.shell
    entropia.homeManagerModules.vencord
  ];

  options.home.entropia = {
    enable = lib.mkEnableOption "unified entropia CLI + shell ecosystem";

    weatherCity = lib.mkOption {
      type = lib.types.str;
      default = "Cuiaba";
      description = "City name exported via ENTROPIA_WEATHER_CITY for the bar weather module.";
    };
  };

  config = lib.mkIf cfg.enable {
    fonts.fontconfig.enable = true;
    home.packages = [pkgs.ibm-plex];

    home.sessionVariables = lib.mkIf (cfg.weatherCity != "") {
      ENTROPIA_WEATHER_CITY = cfg.weatherCity;
    };

    gtk = {
      gtk3.extraCss = ''
        @import url("file://${gtk3Css}");
      '';
      gtk4.extraCss = ''
        @import url("file://${gtk4Css}");
      '';
    };

    home.activation.restartEntropiaShell = lib.hm.dag.entryAfter ["linkGeneration" "installPackages"] ''
      if [ -n "''${WAYLAND_DISPLAY:-}" ] && command -v entropia >/dev/null 2>&1; then
        target_shell="$(readlink -f "${config.xdg.dataHome}/entropia/shell" 2>/dev/null || true)"
        if [ -n "$target_shell" ] && pgrep -f "quickshell.*entropia-shell" >/dev/null 2>&1; then
          if ! pgrep -f "quickshell.*$target_shell" >/dev/null 2>&1; then
            $DRY_RUN_CMD entropia shell -k >/dev/null 2>&1 || true
            $DRY_RUN_CMD entropia shell -d >/dev/null 2>&1 || true
          fi
        fi
      fi
    '';
  };
}
