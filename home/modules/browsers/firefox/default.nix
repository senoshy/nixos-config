{
  betterfox,
  entropia,
  ...
}: {
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.home.browsers;

  betterfoxPrefs = builtins.readFile "${betterfox}/user.js";
  userJSContent = builtins.readFile ./user.js;

  parseUserJS = content: let
    lines = lib.splitString "\n" content;
    validLines =
      builtins.filter (
        line: (builtins.match ''user_pref\("([^"]+)",[[:space:]]*(.+)\);'' line) != null
      )
      lines;
    toAttr = line: let
      match = builtins.match ''user_pref\("([^"]+)",[[:space:]]*(.+)\);'' line;
      key = builtins.elemAt match 0;
      rawValue = lib.strings.removeSuffix ";" (builtins.elemAt match 1);
      value =
        if rawValue == "true"
        then true
        else if rawValue == "false"
        then false
        else if (builtins.match "^[0-9]+$") rawValue != null
        then lib.toInt rawValue
        else if (builtins.match ''^".*"$'' rawValue) != null
        then lib.strings.removePrefix "\"" (lib.strings.removeSuffix "\"" rawValue)
        else rawValue;
    in {
      name = key;
      inherit value;
    };
  in
    lib.listToAttrs (map toAttr validLines);
in {
  imports = [
    entropia.homeManagerModules.firefox
  ];

  options.home.browsers = {
    enable = lib.mkEnableOption "firefox browser module";

    defaultBrowser = lib.mkOption {
      type = lib.types.enum ["firefox" "chromium"];
      default = "firefox";
      description = "Which installed browser is the default for http/https/html mime types.";
    };
  };

  config = lib.mkIf cfg.enable {
    entropia.firefox.profile = "senoshy";

    home.sessionVariables = {
      MOZ_ENABLE_WAYLAND = "1";
    };

    xdg.mimeApps = {
      enable = lib.mkDefault true;
      defaultApplications = lib.mkIf (cfg.defaultBrowser == "firefox") {
        "text/html" = "firefox.desktop";
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
        "x-scheme-handler/about" = "firefox.desktop";
        "x-scheme-handler/unknown" = "firefox.desktop";
      };
    };

    programs.librewolf.enable = true;

    programs.firefox = {
      enable = lib.mkDefault true;
      package = pkgs.firefox;
      policies = {
        InstallAddonsPermission = {
          Default = true;
        };
        inherit ((import ./extensions.nix)) ExtensionSettings;
      };
      profiles = {
        "senoshy" = {
          id = 0;
          isDefault = true;
          preConfig = betterfoxPrefs;
          settings =
            parseUserJS userJSContent
            // {
              "browser.tabs.inTitlebar" = 0;
              "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
              "browser.uiCustomization.state" = builtins.toJSON {
                placements = {
                  widget-overflow-fixed-list = [];
                  unified-extensions-area = [];
                  nav-bar = [
                    "back-button"
                    "forward-button"
                    "stop-reload-button"
                    "urlbar-container"
                    "downloads-button"
                    "unified-extensions-button"
                  ];
                  toolbar-menubar = ["menubar-items"];
                  TabsToolbar = [
                    "tabbrowser-tabs"
                    "new-tab-button"
                    "alltabstoolbar"
                  ];
                  vertical-tabs = [];
                  PersonalToolbar = ["personal-bookmarks"];
                };
                seen = ["developer-button"];
                dirtyAreaCache = [
                  "nav-bar"
                  "PersonalToolbar"
                  "toolbar-menubar"
                  "TabsToolbar"
                  "unified-extensions-area"
                  "vertical-tabs"
                ];
                currentVersion = 20;
                newElementCount = 2;
              };
            };
          search = import ./search.nix {inherit config pkgs lib;};
          bookmarks = import ./bookmarks.nix;
        };
      };
    };
  };
}
