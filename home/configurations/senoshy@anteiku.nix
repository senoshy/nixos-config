{
  self,
  config,
  pkgs,
  lib,
  ...
}: {
  nix.checkConfig = false;
  nix.package = pkgs.nix;
  nix.settings.extra-experimental-features = ["flakes" "nix-command"];

  xdg.enable = true;
  services.kanshi.enable = true;
  services.network-manager-applet.enable = true;

  home.zsh.enable = true;
  home.theme.enable = true;
  home.entropia.enable = true;
  home.hyprland.enable = true;
  home.kitty.enable = true;
  home.zathura.enable = true;
  home.browsers.firefox.enable = true;
  home.browsers.chromium.enable = true;
  home.dev.enable = true;
  home.zed.enable = true;
  home.gpg.enable = true;
  home.roblox.enable = true;
  home.obsidian.enable = true;

  programs.yazi.enable = true;

  programs.git = {
    enable = true;

    signing = {
      key = "A9B851A736C32C90";
      signByDefault = true;
    };

    settings = {
      user.name = "senoshy";
      user.email = "riu@wiredbeing.com";
      init.defaultBranch = "master";
      url."https://github.com/".insteadOf = [
        "gh:"
        "github:"
      ];
    };
  };

  home.packages = with pkgs; [
    fzf
    jq
    btop
    duf
    qview
    krita
    element-desktop
    discord
    (pkgs.symlinkJoin {
      name = "spotify";
      paths = [pkgs.spotify];
      buildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/spotify \
          --add-flags "--enable-features=UseOzonePlatform --ozone-platform=wayland --disable-features=WaylandFractionalScaleV1"
      '';
    })
    telegram-desktop
    vlc
    yt-dlp
    ffmpeg
    proton-vpn
    bitwarden-desktop
    antigravity-cli
    opencode
    logisim-evolution
  ];

  xdg.desktopEntries."element-desktop" = {
    name = "Element";
    type = "Application";
    exec = "element-desktop --password-store=gnome-libsecret %U";
    icon = "element-desktop";
    categories = ["Network" "InstantMessaging"];
    mimeType = ["x-scheme-handler/matrix"];
    startupNotify = true;
  };

  xdg.desktopEntries.crunchyroll = {
    name = "Crunchyroll";
    genericName = "Anime Streaming";
    comment = "Watch anime on Crunchyroll";
    type = "Application";
    exec = ''brave --app="https://crunchyroll.com"'';
    icon = "crunchyroll";
    categories = ["AudioVideo" "Video" "Network"];
    startupNotify = true;
  };

  xdg.desktopEntries.whatsapp = {
    name = "Whatsapp";
    genericName = "Message App";
    type = "Application";
    exec = ''brave --app="https://web.whatsapp.com/"'';
    icon = "whatsapp";
    categories = ["AudioVideo" "Video" "Network"];
    startupNotify = true;
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      identityFile = "/run/secrets/ssh_private_key";
      identitiesOnly = true;
    };
  };

  programs.home-manager.enable = true;
  home.stateVersion = "26.05";
}
