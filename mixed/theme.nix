{pkgs, ...}: {
  config.lib.theme = {
    cursor = {
      package = pkgs.winxp-cursors;
      name = "WinXP";
      size = 20;
    };
  };
}
