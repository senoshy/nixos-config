{nix-gaming, ...}: {
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.audio;
in {
  imports = [nix-gaming.nixosModules.pipewireLowLatency];

  options.audio.enable = lib.mkEnableOption "audio";

  config = lib.mkIf cfg.enable {
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

      extraConfig.pipewire."99-echo-cancel" = {
        "context.modules" = [
          {
            name = "libpipewire-module-echo-cancel";
            args = {
              "library.name" = "aec/libspa-aec-webrtc";
              "node.description" = "Echo & Noise Cancelling";
              "aec.args" = {
                "webrtc.gain_control" = true;
                "webrtc.noise_suppression" = true;
                "webrtc.extended_filter" = true;
                "webrtc.high_pass_filter" = true;
              };
              "capture.props" = {
                "node.name" = "echo-cancel-capture";
              };
              "source.props" = {
                "node.name" = "echo-cancel-source";
                "node.description" = "Noise & Echo Cancelled Mic";
              };
              "sink.props" = {
                "node.name" = "echo-cancel-sink";
                "node.description" = "Echo Cancel Reference Sink";
              };
              "playback.props" = {
                "node.name" = "echo-cancel-playback";
              };
            };
          }
        ];
      };
    };

    environment.systemPackages = with pkgs; [
      playerctl
    ];
  };
}
