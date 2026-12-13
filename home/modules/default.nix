_: {
  flake.homeManagerModules = {
    theme = ./theme.nix;
    xdg = ./xdg.nix;
    kanshi = ./kanshi/kanshi.nix;
    zsh = ./zsh;
    entropia = ./entropia.nix;
    hyprland = ./hyprland.nix;
    kitty = ./kitty.nix;
    zathura = ./zathura.nix;
    zed = ./zed.nix;
    dev = ./dev.nix;
    gpg = ./gpg.nix;
    roblox = ./roblox.nix;
    obsidian = ./obsidian.nix;
    browsers = ./browsers;
  };
}
