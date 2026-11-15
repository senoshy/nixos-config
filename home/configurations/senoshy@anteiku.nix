{self, ...}: {
  config,
  pkgs,
  lib,
  ...
}: let
  sshConfigPath = "${config.home.homeDirectory}/.ssh";
in {
  nix.checkConfig = false;
  nix.package = pkgs.nix;
  nix.settings.extra-experimental-features = ["flakes" "nix-command"];
  
  programs.git = {
    enable = true;

    signing = {
      key = "";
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
      zathura
      kdePackages.kservice
      krita
      element-desktop
      discord
      spotify
      telegram-desktop
      vlc
      yt-dlp
      mpv
      ffmpeg
  ];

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
