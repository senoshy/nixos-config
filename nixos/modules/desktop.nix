{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.desktop;
  inherit (config.lib.theme) cursor;
in {
  options.desktop.enable = lib.mkEnableOption "desktop environment, display manager, and session services";

  config = lib.mkIf cfg.enable {
    xdg.portal.enable = true;

    services.dbus = {
      packages = [pkgs.dconf];
      implementation = lib.mkDefault "broker";
    };

    programs.dconf.enable = true;
    programs.xfconf.enable = true;

    services.flatpak.enable = true;
    services.gvfs.enable = true;
    services.udisks2.enable = true;
    services.upower.enable = true;
    services.blueman.enable = true;
    services.ratbagd.enable = true;
    services.speechd.enable = lib.mkForce false;

    systemd.user.services = {
      speech-dispatcher.enable = false;
      gvfs-afc-volume-monitor.enable = false;
      gvfs-goa-volume-monitor.enable = false;
      gvfs-gphoto2-volume-monitor.enable = false;
    };

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      FREETYPE_PROPERTIES = "cff:no-stem-darkening=0 autofitter:no-stem-darkening=0";
      XCURSOR_THEME = cursor.name;
      XCURSOR_SIZE = toString cursor.size;
    };

    services.displayManager.defaultSession = "hyprland-uwsm";

    services.displayManager.sddm = {
      enable = lib.mkDefault true;
      wayland.enable = lib.mkDefault true;
      settings = {
        Theme = {
          CursorTheme = cursor.name;
          CursorSize = cursor.size;
        };
      };
    };

    systemd.services.display-manager.environment = {
      XCURSOR_PATH = "${cursor.package}/share/icons:/run/current-system/sw/share/icons";
      XCURSOR_THEME = cursor.name;
      XCURSOR_SIZE = toString cursor.size;
    };

    programs.qylock = {
      enable = true;
      theme = "nier-automata";
    };

    services.gnome.gnome-keyring.enable = lib.mkDefault true;

    security.pam.services = {
      sddm.enableGnomeKeyring = true;
      login.enableGnomeKeyring = true;
      login.gnupg.enable = true;
    };

    programs.hyprland.enable = lib.mkDefault true;
    programs.hyprland.withUWSM = lib.mkDefault true;
  };
}
