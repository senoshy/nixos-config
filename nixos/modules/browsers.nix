{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.browsers.chromium;
  inherit (config.lib.browsers) homepage defaultSearch searchUrl suggestUrl;

  siteSearchSettings =
    map (e: {
      inherit (e) name shortcut url featured;
    })
    config.lib.browsers.engines;

  managedBookmarks =
    map (folder: {
      inherit (folder) name;
      children = folder.items;
    })
    config.lib.browsers.bookmarks;

  sharedUsabilityPolicy = {
    HomepageIsNewTabPage = false;
    ShowHomeButton = true;
    SiteSearchSettings = siteSearchSettings;
  };
in {
  options.browsers.chromium = {
    enable = lib.mkEnableOption "ungoogled-chromium and brave policies";
  };

  config = lib.mkIf cfg.enable {
    programs.chromium = {
      enable = true;

      homepageLocation = homepage;
      defaultSearchProviderEnabled = true;
      defaultSearchProviderSearchURL = searchUrl;
      defaultSearchProviderSuggestURL = suggestUrl;

      extraOpts =
        sharedUsabilityPolicy
        // {
          BrowserSignin = 0;
          SyncDisabled = true;

          PasswordManagerEnabled = false;

          AutofillAddressEnabled = false;
          AutofillCreditCardEnabled = false;

          TranslateEnabled = false;

          MetricsReportingEnabled = false;

          SearchSuggestEnabled = false;

          DoNotTrackEnabled = true;

          BlockThirdPartyCookies = true;

          NetworkPredictionOptions = 2;

          DnsOverHttpsMode = "off";

          DefaultBrowserSettingEnabled = false;

          PromptForDownloadLocation = true;

          WebRtcIPHandlingPolicy = 2;

          ChromeVariations = 2;

          URLBlocklist = [
            "platform.twitter.com/*"
            "platform.instagram.com/*"
            "embed.reddit.com/*"
            "www.tiktok.com/embed/*"
          ];

          ManagedBookmarks = managedBookmarks;
        };

      initialPrefs = {
        homepage_is_newtabpage = false;
        inherit homepage;
        "browser.show_home_button" = true;
      };
    };

    environment.systemPackages = [pkgs.brave];

    environment.etc."brave/policies/managed/debloat.json".text = builtins.toJSON {
      BraveRewardsDisabled = true;
      BraveWalletDisabled = true;
      BraveVPNDisabled = true;
      BraveAIChatEnabled = false;
      BraveLeoEnabled = false;
      BraveNewsDisabled = true;
      TorDisabled = true;
    };

    environment.etc."brave/policies/managed/usability.json".text = builtins.toJSON (
      sharedUsabilityPolicy
      // {
        DefaultSearchProviderEnabled = true;
        DefaultSearchProviderName = "DuckDuckGo";
        DefaultSearchProviderSearchURL = searchUrl;
        DefaultSearchProviderSuggestURL = suggestUrl;
        DefaultSearchProviderKeyword = defaultSearch;

        ManagedBookmarks = [{toplevel_name = "Bookmarks";}] ++ managedBookmarks;

        HomepageLocation = homepage;
        BookmarkBarEnabled = true;
      }
    );
  };
}
