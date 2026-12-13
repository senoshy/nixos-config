_: {
  flake.nixosModules = {
    nix = ./nix.nix;
    flake = ./flake.nix;
    zsh = ./zsh.nix;
    gaming = ./gaming.nix;
    audio = ./audio.nix;
    fonts = ./fonts.nix;
    browsers = ./browsers.nix;
    desktop = ./desktop.nix;
  };
}
