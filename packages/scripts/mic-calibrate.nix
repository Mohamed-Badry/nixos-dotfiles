{
  writeShellApplication,
  pipewire,
  wireplumber,
  jq,
  libnotify,
}:
writeShellApplication {
  name = "mic-calibrate";
  runtimeInputs = [
    pipewire
    wireplumber
    jq
    libnotify
  ];
  text = ''
    hw_pct="''${1:-85}"
    nc_pct="''${2:-80}"
    hw_pct="''${hw_pct%\%}"
    nc_pct="''${nc_pct%\%}"

    if ! [[ "$hw_pct" =~ ^[0-9]+$ ]] || ! [[ "$nc_pct" =~ ^[0-9]+$ ]]; then
      echo "Usage: mic-calibrate [hw_percent=85] [nc_percent=80]" >&2
      exit 1
    fi

    dump="$(pw-dump)"

    hw_id="$(printf '%s' "$dump" | jq -r '
      first(
        .[]
        | select(
            .type == "PipeWire:Interface:Node"
            and .info.props["media.class"] == "Audio/Source"
            and ((.info.props["node.name"] // "") | test("^alsa_input\\.pci-.*\\.analog-stereo$"))
          )
        | .id
      ) // empty
    ')"

    nc_id="$(printf '%s' "$dump" | jq -r '
      first(
        .[]
        | select(
            .type == "PipeWire:Interface:Node"
            and .info.props["node.name"] == "effect_output.rnnoise"
          )
        | .id
      ) // empty
    ')"

    if [ -z "$hw_id" ] && [ -z "$nc_id" ]; then
      echo "mic-calibrate: no matching PipeWire mic nodes found" >&2
      exit 1
    fi

    summary=()

    if [ -n "$hw_id" ]; then
      wpctl set-mute "$hw_id" 0
      wpctl set-volume "$hw_id" "''${hw_pct}%"
      summary+=("Hardware mic (#''${hw_id}): ''${hw_pct}%")
    else
      echo "mic-calibrate: hardware mic node not found" >&2
    fi

    if [ -n "$nc_id" ]; then
      wpctl set-mute "$nc_id" 0
      wpctl set-volume "$nc_id" "''${nc_pct}%"
      wpctl set-default "$nc_id"
      summary+=("Noise Cancelled Mic (#''${nc_id}): ''${nc_pct}% (default)")
    else
      echo "mic-calibrate: Noise Cancelled Mic (effect_output.rnnoise) not found" >&2
    fi

    printf '%s\n' "''${summary[@]}"

    if [ ! -t 1 ] && [ -n "''${WAYLAND_DISPLAY:-''${DISPLAY:-}}" ]; then
      notify-send -h string:category:system -t 2000 "Mic Calibrated" "$(printf '%s\n' "''${summary[@]}")" || true
    fi
  '';
}
