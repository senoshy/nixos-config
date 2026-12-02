{pkgs, ...}: {
  config.lib.theme = {
    cursor = {
      package = pkgs.windows-cursors-modern;
      name = "windows-cursors-modern-white";
      size = 20;
    };
  };
}
