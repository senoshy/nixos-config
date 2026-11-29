_: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.home.roblox;

  soberSettings = {
    allow_gamepad_permission = true;
    close_on_leave = false;
    discord_rpc_enabled = true;
    enable_gamemode = true;
    enable_hidpi = false;
    enable_mobile_home_screen = false;
    graphics_optimization_mode = "balanced";
    touch_mode = "off";
    use_console_experience = false;
    use_libsecret = true;
    use_opengl = false;
  };

  soberSettingsFile = pkgs.writeText "sober-config.json" (builtins.toJSON soberSettings);

  soberDesktopItem = pkgs.makeDesktopItem {
    name = "org.vinegarhq.Sober";
    desktopName = "Roblox";
    genericName = "Roblox Player";
    comment = "Play, chat & explore on Roblox";
    exec = "flatpak run --branch=stable --arch=x86_64 --command=sober --file-forwarding org.vinegarhq.Sober -- @@u %u @@";
    icon = "org.vinegarhq.Sober";
    terminal = false;
    categories = ["Game"];
    keywords = [
      "roblox"
      "sober"
      "game"
      "gaming"
      "player"
    ];
    mimeTypes = [
      "x-scheme-handler/roblox"
      "x-scheme-handler/roblox-player"
    ];
    extraConfig = {
      PrefersNonDefaultGPU = "true";
      SingleMainWindow = "true";
    };
    actions.open-settings = {
      name = "Settings";
      exec = "flatpak run --branch=stable --arch=x86_64 --command=sober org.vinegarhq.Sober config";
    };
  };
in {
  options.home.roblox = {
    enable = lib.mkEnableOption "Roblox (Sober) and Roblox Studio (Vinegar) integration";
  };

  config = lib.mkIf cfg.enable {
    programs.vinegar = {
      enable = true;

      settings = {
        studio = {
          renderer = "DXVK";
          gamemode = true;
          discord_rpc = true;

          env = {
            WINEFSYNC = "1";
            WINEDEBUG = "-all";
            DXVK_STATE_CACHE = "1";
          };

          fflags.DFIntTaskSchedulerTargetFps = 60;
        };
      };
    };

    xdg.desktopEntries = {
      "org.vinegarhq.Vinegar" = {
        name = "Roblox Studio";
        genericName = "Studio";
        comment = "Run Roblox Studio on Linux";
        exec = "vinegar %u";
        icon = "org.vinegarhq.Vinegar.studio";
        terminal = false;
        categories = ["Development" "Game"];
        mimeType = [
          "application/x-roblox-place"
          "application/x-roblox-model"
          "x-scheme-handler/roblox-studio"
          "x-scheme-handler/roblox-studio-auth"
        ];
        actions.manage = {
          name = "Manage";
          exec = "vinegar manage";
        };
      };
    };

    # Place the Sober override in ~/.local/share/applications ($XDG_DATA_HOME)
    # so it takes precedence over /var/lib/flatpak/exports/share/applications,
    # which appears before ~/.nix-profile/share in $XDG_DATA_DIRS.
    xdg.dataFile."applications/org.vinegarhq.Sober.desktop".source = "${soberDesktopItem}/share/applications/org.vinegarhq.Sober.desktop";

    xdg.mimeApps.defaultApplications = {
      "application/x-roblox-place" = "org.vinegarhq.Vinegar.desktop";
      "application/x-roblox-model" = "org.vinegarhq.Vinegar.desktop";
      "x-scheme-handler/roblox-studio" = "org.vinegarhq.Vinegar.desktop";
      "x-scheme-handler/roblox-studio-auth" = "org.vinegarhq.Vinegar.desktop";
      "x-scheme-handler/roblox" = "org.vinegarhq.Sober.desktop";
      "x-scheme-handler/roblox-player" = "org.vinegarhq.Sober.desktop";
    };

    # Sober runs in a Flatpak sandbox and mutates config.json, so it cannot be
    # a read-only symlink into /nix/store. Merge our native-desktop defaults
    # into a writable file while preserving any extra keys Sober writes.
    home.activation.configureSober = lib.hm.dag.entryAfter ["writeBoundary"] ''
      sober_dir="${config.home.homeDirectory}/.var/app/org.vinegarhq.Sober/config/sober"
      sober_cfg="$sober_dir/config.json"

      if [ -z "''${DRY_RUN:-}" ]; then
        mkdir -p "$sober_dir"
        if [ -f "$sober_cfg" ] && ${lib.getExe pkgs.jq} -e . "$sober_cfg" >/dev/null 2>&1; then
          tmp_cfg="$(mktemp "$sober_dir/config.json.XXXXXX")"
          ${lib.getExe pkgs.jq} -s '.[0] * .[1]' "$sober_cfg" ${soberSettingsFile} > "$tmp_cfg"
          mv "$tmp_cfg" "$sober_cfg"
        else
          install -m 644 ${soberSettingsFile} "$sober_cfg"
        fi
      fi
    '';
  };
}
