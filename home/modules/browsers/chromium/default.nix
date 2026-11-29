_: {
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.home.browsers.chromium;
  browserVersion = lib.versions.major pkgs.ungoogled-chromium.version;
in {
  options.home.browsers.chromium = {
    enable = lib.mkEnableOption "ungoogled-chromium module";
  };

  config = lib.mkIf cfg.enable {
    programs.chromium = {
      enable = true;
      package = pkgs.ungoogled-chromium;
      extensions = import ./extensions.nix {inherit browserVersion;};
      dictionaries = with pkgs.hunspellDictsChromium; [en_US];
      commandLineArgs = [
        "--enable-features=VaapiVideoDecoder,VaapiVideoEncoder"
        "--ignore-gpu-blocklist"
        "--enable-gpu-rasterization"
        "--enable-zero-copy"
      ];
    };

    xdg.mimeApps = {
      enable = lib.mkDefault true;
      defaultApplications = lib.mkIf (config.home.browsers.defaultBrowser == "chromium") {
        "text/html" = "chromium-browser.desktop";
        "x-scheme-handler/http" = "chromium-browser.desktop";
        "x-scheme-handler/https" = "chromium-browser.desktop";
        "x-scheme-handler/about" = "chromium-browser.desktop";
        "x-scheme-handler/unknown" = "chromium-browser.desktop";
      };
    };
  };
}
