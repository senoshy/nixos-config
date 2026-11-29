{pkgs, ...}: {
  config.lib.theme = {
    cursor = {
      package = pkgs.aosp-cursors;
      name = "aosp-cursors";
      size = 24;
    };
  };
}
