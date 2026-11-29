_: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.home.theme;
  inherit (config.lib.theme) cursor;
in {
  options.home.theme = {
    enable = lib.mkEnableOption "GTK, Qt, and cursor theme";
  };

  config = lib.mkIf cfg.enable {
    dconf.enable = true;
    dconf.settings = {
      "org/gnome/desktop/interface" = {
        cursor-theme = cursor.name;
        cursor-size = cursor.size;
      };
    };

    home.pointerCursor = {
      enable = true;
      inherit (cursor) package name size;
    };

    gtk = {
      enable = true;
      colorScheme = "dark";

      gtk3.extraConfig.gtk-decoration-layout = "";
      gtk4.extraConfig.gtk-decoration-layout = "";

      font = {
        name = "Inter";
        size = 11;
      };

      theme = {
        name = "adw-gtk3";
        package = pkgs.adw-gtk3;
      };

      cursorTheme = {
        inherit (cursor) name package;
      };

      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };

      gtk3.bookmarks = [
        "file://${config.xdg.userDirs.documents}"
        "file://${config.xdg.userDirs.download}"
        "file://${config.xdg.userDirs.videos}"
        "file://${config.xdg.userDirs.pictures}"
        "file://${config.xdg.userDirs.projects}"
      ];
    };

    qt = {
      enable = true;
      platformTheme.name = "qt6ct";
    };

    home.packages = with pkgs; [
      glib
      gsettings-desktop-schemas
      dconf-editor
      procps
      libadwaita
      gtk4
      adwaita-icon-theme
      tumbler
      ffmpegthumbnailer
      kdePackages.qt6ct
      libsForQt5.qt5ct
    ];

    home.file = {
      "${config.home.homeDirectory}/.config/kdeglobals".text = ''
        [General]
        ColorScheme=BreezeDark

        [Icons]
        Theme=Papirus-Dark

        [KFileDialog Settings]
        Places Icons Auto-resize=false
        Places Icons Static Size=22
        Preview Thumbnails=true
        Preview Width=280
      '';

      "${config.home.homeDirectory}/.config/qt5ct/qt5ct.conf".text = ''
        [Appearance]
        style=windows
        icon_theme=Papirus-Dark
      '';

      "${config.home.homeDirectory}/.config/qt6ct/qt6ct.conf".text = ''
        [Appearance]
        style=windows
        icon_theme=Papirus-Dark
      '';
    };
  };
}
