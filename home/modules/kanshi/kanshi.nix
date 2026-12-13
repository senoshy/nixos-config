{
  config,
  lib,
  ...
}: let
  cfg = config.services.kanshi;
in {
  config = lib.mkIf cfg.enable {
    services.kanshi = {
      systemdTarget = "graphical-session.target";
      settings = [
        {
          profile = {
            name = "home";
            outputs = [
              {
                criteria = "HDMI-A-1";
                status = "enable";
                mode = "1920x1080@120.00Hz";
                position = "0,0";
                scale = 1.0;
              }
              {
                criteria = "eDP-1";
                status = "disable";
              }
            ];
          };
        }
        {
          profile = {
            name = "portable";
            outputs = [
              {
                criteria = "eDP-1";
                mode = "1366x768@59.97Hz";
                position = "0,0";
              }
            ];
          };
        }
      ];
    };
  };
}
