{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Realtek ALC256 (ASUS FX506HC, model=alc256-asus-headset) exposes a shared
  # Mic Boost (0..3 -> 0/+10/+20/+30 dB) and Capture (0..63 -> -17.25..+30 dB)
  # under analog-input-mic.conf. Above step 1 (+10 dB), ALC256's analog boost
  # injects loud static, so cap Mic Boost at volume-limit = 1 (+10 dB max).
  # Also keep headset mic priority above internal mic, fix Headphone jack
  # detection, and lock Internal Mic Boost to 0 dB if present.
  acpPaths =
    pkgs.runCommand "alsa-card-profile-paths"
      {
        src = "${config.services.pipewire.package}/share/alsa-card-profile/mixer/paths";
      }
      ''
        cp -r "$src" "$out"
        chmod -R u+w "$out"
        substituteInPlace "$out/analog-input-mic.conf" \
          --replace-fail \
            $'[Element Mic Boost]\nrequired-any = any\nswitch = select\nvolume = merge\noverride-map.1 = all\noverride-map.2 = all-left,all-right' \
            $'[Element Mic Boost]\nrequired-any = any\nswitch = select\nvolume = merge\nvolume-limit = 1\noverride-map.1 = all\noverride-map.2 = all-left,all-right'
        substituteInPlace "$out/analog-input-headset-mic.conf" \
          --replace-fail \
            'priority = 88' \
            'priority = 95' \
          --replace-fail \
            $'[Jack Headphone]\nstate.plugged = unknown' \
            $'[Jack Headphone]\nstate.plugged = yes\nstate.unplugged = no'
        substituteInPlace "$out/analog-input-internal-mic.conf" \
          --replace-fail \
            $'[Element Internal Mic Boost]\nrequired-any = any\nswitch = select\nvolume = merge\noverride-map.1 = all\noverride-map.2 = all-left,all-right' \
            $'[Element Internal Mic Boost]\nrequired-any = any\nswitch = select\nvolume = zero'
      '';
in
{
  environment.systemPackages = [
    pkgs.myPkgs.mic-calibrate
  ];

  systemd.user.services.wireplumber.environment.ACP_PATHS_DIR =
    lib.mkIf config.my.hardware.asus.enable "${acpPaths}";

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    extraConfig.pipewire."99-rnnoise-noise-suppression" = {
      "context.modules" = [
        {
          name = "libpipewire-module-filter-chain";
          flags = [ "nofail" ];
          args = {
            "node.description" = "Noise Cancelled Mic";
            "media.name" = "Noise Cancelled Mic";
            "node.latency" = "1024/48000";
            "audio.rate" = 48000;
            "audio.position" = [ "MONO" ];
            "filter.graph" = {
              nodes = [
                {
                  type = "builtin";
                  name = "highpass";
                  label = "bq_highpass";
                  control = {
                    "Freq" = 95.0;
                    "Q" = 0.707;
                  };
                }
                {
                  type = "ladspa";
                  name = "rnnoise";
                  plugin = "${pkgs.rnnoise-plugin}/lib/ladspa/librnnoise_ladspa.so";
                  label = "noise_suppressor_mono";
                  control = {
                    "VAD Threshold (%)" = 35.0;
                    "VAD Grace Period (ms)" = 250.0;
                    "Retroactive VAD Grace (ms)" = 50.0;
                  };
                }
                {
                  type = "builtin";
                  name = "presence";
                  label = "bq_peaking";
                  control = {
                    "Freq" = 3200.0;
                    "Q" = 0.9;
                    "Gain" = 2.5;
                  };
                }
                {
                  type = "builtin";
                  name = "lowpass";
                  label = "bq_lowpass";
                  control = {
                    "Freq" = 12000.0;
                    "Q" = 0.707;
                  };
                }
                {
                  type = "ladspa";
                  name = "compressor";
                  plugin = "${pkgs.ladspaPlugins}/lib/ladspa/sc4m_1916.so";
                  label = "sc4m";
                  control = {
                    "RMS/peak" = 0.5;
                    "Attack time (ms)" = 10.0;
                    "Release time (ms)" = 120.0;
                    "Threshold level (dB)" = -22.0;
                    "Ratio (1:n)" = 2.8;
                    "Knee radius (dB)" = 6.0;
                    "Makeup gain (dB)" = 9.0;
                  };
                }
                {
                  type = "ladspa";
                  name = "limiter";
                  plugin = "${pkgs.ladspaPlugins}/lib/ladspa/fast_lookahead_limiter_1913.so";
                  label = "fastLookaheadLimiter";
                  control = {
                    "Input gain (dB)" = 0.0;
                    "Limit (dB)" = -2.0;
                    "Release time (s)" = 0.08;
                  };
                }
              ];
              links = [
                {
                  output = "highpass:Out";
                  input = "rnnoise:Input";
                }
                {
                  output = "rnnoise:Output";
                  input = "presence:In";
                }
                {
                  output = "presence:Out";
                  input = "lowpass:In";
                }
                {
                  output = "lowpass:Out";
                  input = "compressor:Input";
                }
                {
                  output = "compressor:Output";
                  input = "limiter:Input 1";
                }
                {
                  output = "compressor:Output";
                  input = "limiter:Input 2";
                }
              ];
              inputs = [ "highpass:In" ];
              outputs = [ "limiter:Output 1" ];
            };
            "capture.props" = {
              "node.name" = "effect_input.rnnoise";
              "node.passive" = true;
              "channelmix.normalize" = true;
            };
            "playback.props" = {
              "node.name" = "effect_output.rnnoise";
              "media.class" = "Audio/Source";
              "priority.session" = 2500;
            };
          };
        }
      ];
    };
  };
}
