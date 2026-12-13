{
  config,
  lib,
  ...
}: let
  cfg = config.home.browsers;
  desktopByBrowser = {
    firefox = "firefox.desktop";
    chromium = "chromium-browser.desktop";
  };
  defaultDesktop = desktopByBrowser.${cfg.defaultBrowser};
  anyBrowserEnabled = cfg.firefox.enable || cfg.chromium.enable;
in {
  imports = [
    ./firefox
    ./chromium
  ];

  options.home.browsers = {
    defaultBrowser = lib.mkOption {
      type = lib.types.enum ["firefox" "chromium"];
      default = "firefox";
      description = "Which installed browser is the default for http/https/html mime types.";
    };
  };

  config = lib.mkIf anyBrowserEnabled {
    xdg.mimeApps = {
      enable = lib.mkDefault true;
      defaultApplications = {
        "text/html" = defaultDesktop;
        "x-scheme-handler/http" = defaultDesktop;
        "x-scheme-handler/https" = defaultDesktop;
        "x-scheme-handler/about" = defaultDesktop;
        "x-scheme-handler/unknown" = defaultDesktop;
      };
    };
  };
}
