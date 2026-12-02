{nix-gaming, ...}: {
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.gaming;
in {
  imports = [nix-gaming.nixosModules.platformOptimizations];

  options.gaming.enable = lib.mkEnableOption "gaming";

  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true;
      gamescopeSession.enable = true;
      dedicatedServer.openFirewall = true;
      platformOptimizations.enable = true;
      extraPackages = [pkgs.gamescope];
      extraCompatPackages = [pkgs.proton-ge-bin];
    };

    boot.kernelModules = ["ntsync"];

    services.udev.extraRules = ''
      KERNEL=="ntsync", MODE="0666"
    '';

    services.scx-loader = {
      enable = true;
      config = {
        default_sched = "scx_lavd";
        default_mode = "Auto";
      };
    };

    services.ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };

    environment.sessionVariables = {
      MESA_SHADER_CACHE_MAX_SIZE = "8G";
    };

    programs.gamemode = {
      enable = true;
      enableRenice = true;
      settings = {
        general = {
          renice = 10;
          ioprio = 0;
          inhibit_screensaver = 1;
          desiredgov = "performance";
        };
        custom = {
          start = "${pkgs.libnotify}/bin/notify-send 'GameMode started'";
          end = "${pkgs.libnotify}/bin/notify-send 'GameMode ended'";
        };
      };
    };

    programs.gamescope = {
      enable = true;
      capSysNice = false;
    };

    systemd.services.sober-install = {
      description = "Install Sober from Flathub (Initial Setup)";
      wants = ["network-online.target"];
      after = ["network-online.target"];
      path = [pkgs.flatpak];

      unitConfig = {
        ConditionPathExists = "!/var/lib/sober-installed";
      };

      script = ''
        set -eu

        flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

        if ! flatpak info --system org.vinegarhq.Sober >/dev/null 2>&1; then
          flatpak install --system --noninteractive --assumeyes flathub org.vinegarhq.Sober
        fi

        touch /var/lib/sober-installed
      '';

      serviceConfig = {
        Type = "oneshot";
        TimeoutStartSec = "20min";
      };
    };

    systemd.timers.sober-install = {
      description = "Run initial Sober Flatpak install after boot";
      wantedBy = ["timers.target"];
      unitConfig = {
        ConditionPathExists = "!/var/lib/sober-installed";
      };
      timerConfig = {
        OnBootSec = "1min";
        Unit = "sober-install.service";
      };
    };

    systemd.services.sober-update = {
      description = "Update Sober Flatpak";
      wants = ["network-online.target"];
      after = ["network-online.target" "sober-install.service"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe pkgs.flatpak} update --system --noninteractive --assumeyes org.vinegarhq.Sober";
      };
    };

    systemd.timers.sober-update = {
      description = "Daily Sober Flatpak update";
      wantedBy = ["timers.target"];
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
        RandomizedDelaySec = "30m";
      };
    };

    environment.systemPackages = with pkgs; [
      heroic
      lutris
      bottles
      prismlauncher
      nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.osu-stable
      r2modman
    ];
  };
}
