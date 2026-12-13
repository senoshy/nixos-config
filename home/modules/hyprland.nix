{
  entropia,
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.home.hyprland;

  qylockRestore = pkgs.writeShellScriptBin "qylock-lock-restore" ''
    hyprctl eval 'hl.config({ misc = { allow_session_lock_restore = true } })' >/dev/null 2>&1 || true
    exec qylock-lock "$@"
  '';
in {
  imports = [
    entropia.homeManagerModules.hyprland
  ];

  options.home.hyprland = {
    enable = lib.mkEnableOption "hyprland config management";
  };

  config = lib.mkIf cfg.enable {
    wayland.windowManager.hyprland = {
      enable = true;
      systemd.enable = false;
    };

    services = {
      hyprpolkitagent.enable = true;
      hypridle = {
        enable = false;
        settings = {
          general = {
            lock_cmd = "qylock-lock-restore";
            before_sleep_cmd = "qylock-lock-restore";
            ignore_dbus_inhibit = false;
          };
          listener = [
            {
              timeout = 600;
              on-timeout = "qylock-lock-restore";
            }
            {
              timeout = 900;
              on-timeout = "hyprctl dispatch dpms off";
              on-resume = "hyprctl dispatch dpms on";
            }
          ];
        };
      };
      cliphist.enable = true;
    };

    xdg.configFile."uwsm/env-hyprland".text = ''
      export QT_QPA_PLATFORMTHEME=qt6ct
    '';

    systemd.user.services = {
      hyprpolkitagent.Unit.ConditionEnvironment = "XDG_CURRENT_DESKTOP=Hyprland";
      cliphist = {
        Unit.ConditionEnvironment = "XDG_CURRENT_DESKTOP=Hyprland";
        Service.ExecStart = lib.mkForce (
          "${lib.getExe' pkgs.wl-clipboard "wl-paste"} --type text --watch "
          + "${lib.getExe pkgs.cliphist} ${lib.escapeShellArgs config.services.cliphist.extraOptions} store"
        );
      };
      cliphist-images.Unit.ConditionEnvironment = "XDG_CURRENT_DESKTOP=Hyprland";
      network-manager-applet = lib.mkIf config.services.network-manager-applet.enable {
        Unit.ConditionEnvironment = "XDG_CURRENT_DESKTOP=Hyprland";
      };
      entropia-shell = lib.mkIf config.home.entropia.enable {
        Unit.ConditionEnvironment = "XDG_CURRENT_DESKTOP=Hyprland";
      };
      kanshi = lib.mkIf config.services.kanshi.enable {
        Unit.ConditionEnvironment = lib.mkForce [
          "WAYLAND_DISPLAY"
          "XDG_CURRENT_DESKTOP=Hyprland"
        ];
      };
    };

    home.packages = with pkgs; [
      qylockRestore
      hyprsunset
      hyprshot
      hyprpicker
      grim
      slurp
      swappy
      pavucontrol
      wl-clipboard
      libnotify
    ];

    home.activation.reloadHyprland = lib.hm.dag.entryAfter ["writeBoundary"] ''
      if command -v hyprctl >/dev/null 2>&1 && [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        $DRY_RUN_CMD hyprctl reload >/dev/null 2>&1 || true
      fi
    '';
  };
}
