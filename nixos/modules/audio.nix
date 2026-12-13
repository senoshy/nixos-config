{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.audio;
in {
  options.audio.enable = lib.mkEnableOption "audio";

  config = lib.mkIf cfg.enable {
    security.rtkit.enable = true;

    security.pam.loginLimits = [
      {
        domain = "@audio";
        item = "rtprio";
        type = "-";
        value = "95";
      }
      {
        domain = "@audio";
        item = "memlock";
        type = "-";
        value = "unlimited";
      }
      {
        domain = "@audio";
        item = "nice";
        type = "-";
        value = "-19";
      }
    ];

    systemd.user.services = let
      audioServiceConfig = {
        MemorySwapMax = 0;
        CPUWeight = 1000;
      };
    in {
      pipewire.serviceConfig = audioServiceConfig;
      "pipewire-pulse".serviceConfig = audioServiceConfig;
      wireplumber.serviceConfig = audioServiceConfig;
    };

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

      extraConfig.pipewire = {
        "10-clock-and-rt" = {
          "context.properties" = {
            "default.clock.rate" = 48000;
            "default.clock.allowed-rates" = [44100 48000];
            "default.clock.quantum" = 1024;
            "default.clock.min-quantum" = 512;
            "default.clock.max-quantum" = 2048;
            "mem.allow-mlock" = true;
            "mem.mlock-all" = false;
          };
        };

        "99-echo-cancel" = {
          "context.modules" = [
            {
              name = "libpipewire-module-echo-cancel";
              args = {
                "library.name" = "aec/libspa-aec-webrtc";
                "node.description" = "Echo & Noise Cancelling";
                "node.latency" = "1024/48000";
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

      extraConfig.pipewire-pulse."10-pulse-buffers" = {
        "pulse.properties" = {
          "pulse.min.req" = "512/48000";
          "pulse.min.frag" = "512/48000";
          "pulse.min.quantum" = "512/48000";
        };
      };

      wireplumber.extraConfig."10-alsa-headroom" = {
        "monitor.alsa.rules" = [
          {
            matches = [
              {"node.name" = "~alsa_output.*";}
              {"node.name" = "~alsa_input.*";}
            ];
            actions = {
              update-props = {
                "api.alsa.headroom" = 512;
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
