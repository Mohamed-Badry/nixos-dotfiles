{
  writeShellApplication,
  symlinkJoin,
  asusctl,
  coreutils,
  gnugrep,
  gnused,
  imagemagick,
  libnotify,
  niri,
  python3,
}:
let
  asusControl = writeShellApplication {
    name = "asus-control";
    runtimeInputs = [
      asusctl
      coreutils
      gnugrep
      gnused
      imagemagick
      libnotify
      niri
      python3
    ];
    text = ''
      if [ -z "''${XDG_RUNTIME_DIR:-}" ]; then
        uid=$(id -u)
        XDG_RUNTIME_DIR="/run/user/$uid"
        export XDG_RUNTIME_DIR
      fi

      if [ -z "''${DBUS_SESSION_BUS_ADDRESS:-}" ] && [ -S "$XDG_RUNTIME_DIR/bus" ]; then
        export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
      fi

      state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/asus-aura"
      color_file="$state_dir/color"
      secondary_color_file="$state_dir/secondary-color"
      mode_file="$state_dir/mode"

      mkdir -p "$state_dir"

      MODES=(static breathe pulse rainbow-cycle rainbow-wave)

      is_hex_color() {
        printf '%s' "$1" | grep -Eiq '^[0-9a-f]{6}$'
      }

      normalize_color() {
        local color
        color=$(printf '%s' "$1" | sed 's/^#//' | tr '[:upper:]' '[:lower:]')
        if is_hex_color "$color"; then
          printf '%s\n' "$color"
          return 0
        fi
        return 1
      }

      noctalia_color() {
        local color=""
        if [ -f "$HOME/.config/niri/noctalia.kdl" ]; then
          color=$(grep -m1 'active-color' "$HOME/.config/niri/noctalia.kdl" 2>/dev/null | sed -E 's/.*"#(.*)".*/\1/' || true)
        fi
        if [ -z "$color" ] && [ -f "$HOME/.config/wezterm/colors/Noctalia.toml" ]; then
          color=$(grep -m1 'bg_color' "$HOME/.config/wezterm/colors/Noctalia.toml" 2>/dev/null | sed -E 's/.*"#(.*)".*/\1/' || true)
        fi
        if is_hex_color "''${color:-}"; then
          normalize_color "$color"
          return 0
        fi
        return 1
      }

      wallpaper_color() {
        local wallpaper="''${1:-}" color
        [ -n "$wallpaper" ] && [ -f "$wallpaper" ] || return 1
        color=$(magick "$wallpaper" -auto-orient -resize '1x1!' -depth 8 -format '%[hex:p{0,0}]' info: 2>/dev/null) || return 1
        normalize_color "$color"
      }

      led_color() {
        local color
        color=$(normalize_color "$1") || return 1

        python3 - "$color" <<'PY'
      import colorsys
      import sys

      hex_color = sys.argv[1]
      r = int(hex_color[0:2], 16) / 255
      g = int(hex_color[2:4], 16) / 255
      b = int(hex_color[4:6], 16) / 255

      h, lightness, saturation = colorsys.rgb_to_hls(r, g, b)

      # Material/Noctalia colors are good UI colors, but laptop RGB LEDs wash out
      # high-lightness pastels. Preserve hue; force saturation and LED-safe lightness.
      saturation = max(saturation, 0.78)
      lightness = min(max(lightness, 0.38), 0.50)

      r, g, b = colorsys.hls_to_rgb(h, lightness, saturation)
      print(f"{round(r * 255):02x}{round(g * 255):02x}{round(b * 255):02x}")
      PY
      }

      pick_primary_color() {
        local wallpaper="''${1:-}" color
        color=$(noctalia_color 2>/dev/null || true)
        if is_hex_color "''${color:-}"; then
          printf '%s\n' "$color"
          return 0
        fi

        color=$(wallpaper_color "$wallpaper" 2>/dev/null || true)
        if is_hex_color "''${color:-}"; then
          printf '%s\n' "$color"
          return 0
        fi

        printf '%s\n' "97cbff"
      }

      pick_secondary_color() {
        printf '%s\n' "000000"
      }

      is_valid_mode() {
        local m
        for m in "''${MODES[@]}"; do
          [ "$m" = "$1" ] && return 0
        done
        return 1
      }

      cycle_mode() {
        local direction="$1" current="$2" i count=''${#MODES[@]}
        for i in "''${!MODES[@]}"; do
          if [ "''${MODES[$i]}" = "$current" ]; then
            if [ "$direction" = "next" ]; then
              printf '%s\n' "''${MODES[$(((i + 1) % count))]}"
            else
              printf '%s\n' "''${MODES[$(((i - 1 + count) % count))]}"
            fi
            return 0
          fi
        done
        printf '%s\n' "''${MODES[0]}"
      }

      active_profile() {
        asusctl profile get 2>/dev/null \
          | sed -n 's/^Active profile:[[:space:]]*//p' \
          | head -n 1 || true
      }

      aura_mode_uses_color() {
        case "$1" in
          static | breathe | stars | highlight | laser | ripple | pulse | comet | flash)
            return 0
            ;;
          *)
            return 1
            ;;
        esac
      }

      aura_mode_body() {
        local mode="$1" color="$2"
        if aura_mode_uses_color "$mode"; then
          printf 'Mode: %s (#%s)\n' "$mode" "$color"
        else
          printf 'Mode: %s\n' "$mode"
        fi
      }

      notify_asus() {
        notify-send -u critical -h string:category:system -t 1200 -a "ASUS Control" "$1" "$2" >/dev/null 2>&1 || true
      }

      apply_aura() {
        local mode="$1" color="$2" secondary_color="$3"
        case "$mode" in
          static)
            asusctl aura effect static -c "$color"
            ;;
          breathe)
            asusctl aura effect breathe --colour "$color" --colour2 "$secondary_color" --speed med
            ;;
          rainbow-cycle)
            asusctl aura effect rainbow-cycle --speed med
            ;;
          rainbow-wave)
            asusctl aura effect rainbow-wave --direction right --speed med
            ;;
          stars)
            asusctl aura effect stars --colour "$color" --colour2 "$secondary_color" --speed med
            ;;
          rain)
            asusctl aura effect rain --speed med
            ;;
          highlight)
            asusctl aura effect highlight -c "$color" --speed med
            ;;
          laser)
            asusctl aura effect laser -c "$color" --speed med
            ;;
          ripple)
            asusctl aura effect ripple -c "$color" --speed med
            ;;
          pulse)
            asusctl aura effect pulse -c "$color"
            ;;
          comet)
            asusctl aura effect comet -c "$color"
            ;;
          flash)
            asusctl aura effect flash -c "$color"
            ;;
          *)
            printf 'Unsupported Aura mode: %s\n' "$mode" >&2
            return 2
            ;;
        esac
      }

      cmd_aura_mode() {
        local action="''${1:-next}" current_mode mode color secondary_color output
        current_mode=$(cat "$mode_file" 2>/dev/null || printf '%s\n' "''${MODES[0]}")

        case "$action" in
          next | prev)
            mode=$(cycle_mode "$action" "$current_mode")
            ;;
          *)
            if is_valid_mode "$action"; then
              mode="$action"
            else
              printf 'Usage: asus-aura-mode [next|prev|%s]\n' "$(IFS='|'; printf '%s' "''${MODES[*]}")" >&2
              exit 2
            fi
            ;;
        esac

        if [ -f "$color_file" ]; then
          color=$(cat "$color_file" 2>/dev/null || true)
        else
          color=$(led_color "$(pick_primary_color "")")
        fi

        secondary_color=$(cat "$secondary_color_file" 2>/dev/null || pick_secondary_color)

        if ! is_hex_color "$color"; then
          color=$(led_color "$(pick_primary_color "")")
        fi

        if ! is_hex_color "$secondary_color"; then
          secondary_color=$(pick_secondary_color)
        fi

        if ! output=$(apply_aura "$mode" "$color" "$secondary_color" 2>&1); then
          notify_asus "ASUS Aura" "$output"
          exit 1
        fi

        printf '%s\n' "$mode" > "$mode_file"
        printf '%s\n' "$color" > "$color_file"
        printf '%s\n' "$secondary_color" > "$secondary_color_file"

        notify_asus "ASUS Aura" "$(aura_mode_body "$mode" "$color")"
      }

      cmd_aura_sync() {
        local wallpaper="''${1:-}" source_color color secondary_color mode
        source_color=$(pick_primary_color "$wallpaper")
        color=$(led_color "$source_color")
        secondary_color=$(pick_secondary_color)
        mode=$(cat "$mode_file" 2>/dev/null || printf '%s\n' "''${MODES[0]}")

        if ! is_valid_mode "$mode"; then
          mode="''${MODES[0]}"
        fi

        printf '%s\n' "$color" > "$color_file"
        printf '%s\n' "$secondary_color" > "$secondary_color_file"

        apply_aura "$mode" "$color" "$secondary_color" >/dev/null 2>&1 || true

        niri msg action load-config-file >/dev/null 2>&1 || true
      }

      cmd_profile_switch() {
        local output profile
        if ! output=$(asusctl profile next 2>&1); then
          notify_asus "ASUS Power Profile" "$output"
          exit 1
        fi

        profile=$(active_profile)
        if [ -z "$profile" ]; then
          profile=$(
            asusctl profile get 2>/dev/null \
              | sed '/^[[:space:]]*$/d' \
              | tail -n 1 \
              | sed 's/.*:[[:space:]]*//' || true
          )
        fi

        [ -n "$profile" ] || profile="unknown"
        notify_asus "ASUS Power Profile" "Switched to: $profile"
      }

      subcommand="''${1:-}"
      [ "$#" -gt 0 ] && shift
      case "$subcommand" in
        aura-mode) cmd_aura_mode "$@" ;;
        aura-sync) cmd_aura_sync "$@" ;;
        profile-switch) cmd_profile_switch "$@" ;;
        *)
          echo "Usage: asus-control <aura-mode|aura-sync|profile-switch> [args...]" >&2
          exit 2
          ;;
      esac
    '';
  };

  mkShim =
    subcmd:
    writeShellApplication {
      name = "asus-${subcmd}";
      text = ''
        exec ${asusControl}/bin/asus-control ${subcmd} "$@"
      '';
    };
in
symlinkJoin {
  name = "asus-control";
  paths = [
    asusControl
    (mkShim "aura-mode")
    (mkShim "aura-sync")
    (mkShim "profile-switch")
  ];
}
