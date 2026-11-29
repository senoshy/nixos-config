{pkgs, ...}: {
  config.lib.theme = {
    cursor = {
      package = pkgs.apple-cursor;
      name = "macOS";
      size = 24;
    };
  };
}
