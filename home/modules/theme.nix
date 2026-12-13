{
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
        font-name = "Inter 11";
        monospace-font-name = "JetBrainsMono Nerd Font 10";
        font-antialiasing = "rgba";
        font-hinting = "slight";
        font-rgba-order = "rgb";
      };
    };

    home.pointerCursor = {
      enable = true;
      inherit (cursor) package name size;
    };

    gtk = {
      enable = true;
      colorScheme = "dark";

      gtk3.extraConfig = {
        gtk-xft-antialias = 1;
        gtk-xft-hinting = 1;
        gtk-xft-hintstyle = "hintslight";
        gtk-xft-rgba = "rgb";
      };
      gtk4.extraConfig = {
        gtk-hint-font-metrics = 1;
        gtk-xft-antialias = 1;
        gtk-xft-hinting = 1;
        gtk-xft-hintstyle = "hintslight";
        gtk-xft-rgba = "rgb";
      };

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

    xdg.configFile = {
      "qt5ct/qt5ct.conf".text = ''
        [Appearance]
        style=windows
        icon_theme=Papirus-Dark

        [Fonts]
        fixed="JetBrainsMono Nerd Font,10,-1,5,50,0,0,0,0,0"
        general="Inter,11,-1,5,50,0,0,0,0,0"
      '';

      "qt6ct/qt6ct.conf".text = ''
        [Appearance]
        style=windows
        icon_theme=Papirus-Dark

        [Fonts]
        fixed="JetBrainsMono Nerd Font,10,-1,5,400,0,0,0,0,0"
        general="Inter,11,-1,5,400,0,0,0,0,0"
      '';
    };
  };
}
