{
  betterfox,
  entropia,
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.home.browsers.firefox;

  betterfoxPrefs = builtins.readFile "${betterfox}/user.js";
  userJSContent = builtins.readFile ./user.js;

  firefoxSearch = {
    force = true;
    default = config.lib.browsers.defaultSearch;
    privateDefault = config.lib.browsers.defaultSearch;
    engines =
      {bing.metaData.hidden = true;}
      // builtins.listToAttrs (map (e: {
          name = e.id;
          value =
            {
              inherit (e) name;
              urls = [{template = e.url;}];
              definedAliases = ["@${e.shortcut}"];
            }
            // lib.optionalAttrs (e ? icon) {inherit (e) icon;}
            // lib.optionalAttrs (e ? iconMapObj) {inherit (e) iconMapObj;};
        })
        config.lib.browsers.engines);
  };

  firefoxBookmarks = {
    force = true;
    settings =
      map (folder: {
        toolbar = true;
        bookmarks = [
          {
            inherit (folder) name;
            bookmarks = folder.items;
          }
        ];
      })
      config.lib.browsers.bookmarks;
  };
in {
  imports = [
    entropia.homeManagerModules.firefox
  ];

  options.home.browsers.firefox = {
    enable = lib.mkEnableOption "firefox browser module";
  };

  config = lib.mkIf cfg.enable {
    entropia.firefox.profile = "senoshy";

    home.sessionVariables = {
      MOZ_ENABLE_WAYLAND = "1";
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
          extraConfig = userJSContent;
          settings = {
            "browser.tabs.inTitlebar" = 0;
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
          search = firefoxSearch;
          bookmarks = firefoxBookmarks;
        };
      };
    };
  };
}
