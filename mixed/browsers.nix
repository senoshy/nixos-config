{pkgs, ...}: {
  config.lib.browsers = {
    homepage = "https://duckduckgo.com";
    defaultSearch = "ddg";
    searchUrl = "https://duckduckgo.com/?q={searchTerms}";
    suggestUrl = "https://duckduckgo.com/ac/?q={searchTerms}&type=list";

    engines = [
      {
        id = "nix-packages";
        name = "Nix Packages";
        shortcut = "np";
        url = "https://search.nixos.org/packages?type=packages&query={searchTerms}";
        featured = true;
        icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
      }
      {
        id = "nix-options";
        name = "Nix Options";
        shortcut = "no";
        url = "https://search.nixos.org/options?type=options&query={searchTerms}";
        featured = false;
        icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
      }
      {
        id = "nixos-wiki";
        name = "NixOS Wiki";
        shortcut = "nw";
        url = "https://wiki.nixos.org/w/index.php?search={searchTerms}";
        featured = false;
        iconMapObj."16" = "https://wiki.nixos.org/favicon.ico";
      }
      {
        id = "google";
        name = "Google";
        shortcut = "google";
        url = "https://www.google.com/search?q={searchTerms}";
        featured = true;
        iconMapObj."16" = "https://www.google.com/favicon.ico";
      }
      {
        id = "home-manager-options";
        name = "Home-manager options";
        shortcut = "hm";
        url = "https://home-manager-options.extranix.com/?query={searchTerms}";
        featured = true;
        icon = "https://home-manager-options.extranix.com/favicon.ico";
      }
    ];

    bookmarks = [
      {
        name = "Nix";
        items = [
          {
            name = "Homepage";
            url = "https://nixos.org/";
          }
          {
            name = "Nix Manual";
            url = "https://nix.dev/manual/nix/2.28/";
          }
          {
            name = "Nix First Steps";
            url = "https://nix.dev/tutorials/first-steps/";
          }
          {
            name = "Nixpkgs Manual";
            url = "https://nixos.org/manual/nixpkgs/stable/";
          }
          {
            name = "NixOS Manual";
            url = "https://nixos.org/manual/nixos/stable/";
          }
          {
            name = "Nixvim Manual";
            url = "https://nix-community.github.io/nixvim/";
          }
        ];
      }
      {
        name = "Dictionary";
        items = [
          {
            name = "english dictionary";
            url = "https://dictionary.cambridge.org/dictionary/english/";
          }
          {
            name = "dicionário de português";
            url = "https://www.dicio.com.br/";
          }
        ];
      }
      {
        name = "Wiki";
        items = [
          {
            name = "Wikipedia";
            url = "https://wikipedia.org/";
          }
          {
            name = "Arch Wiki";
            url = "https://wiki.archlinux.org/";
          }
          {
            name = "Hypr Wiki";
            url = "https://wiki.hypr.land/";
          }
        ];
      }
    ];
  };
}
