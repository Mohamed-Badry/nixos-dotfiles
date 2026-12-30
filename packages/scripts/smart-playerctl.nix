{
  writeShellApplication,
  playerctl,
  libnotify,
  coreutils,
  gnugrep,
}:
writeShellApplication {
  name = "smart-playerctl";
  runtimeInputs = [
    playerctl
    libnotify
    coreutils
    gnugrep
  ];
  text = ''
    command="''${1:-}"
    if [ -z "$command" ]; then
      echo "Usage: smart-playerctl <command [args...]|switch|cycle>" >&2
      exit 1
    fi

    state_file="''${XDG_STATE_HOME:-$HOME/.local/state}/smart-playerctl-last"
    mkdir -p "$(dirname "$state_file")"

    if [ "$command" = "switch" ] || [ "$command" = "cycle" ]; then
      mapfile -t players < <(playerctl --list-all 2>/dev/null | grep -v '^[[:space:]]*$' || true)
      count=''${#players[@]}
      if [ "$count" -eq 0 ]; then
        notify-send -u critical -h string:category:system -t 1200 "Player Control" "No players found"
        exit 0
      fi
      current=$(cat "$state_file" 2>/dev/null || true)
      next=0
      for i in "''${!players[@]}"; do
        if [ "''${players[$i]}" = "$current" ]; then
          next=$(((i + 1) % count))
          break
        fi
      done
      printf '%s\n' "''${players[$next]}" > "$state_file"
      notify-send -u critical -h string:category:system -t 1200 "Player Switched" "Active: ''${players[$next]}"
      exit 0
    fi

    target=""
    while IFS= read -r player; do
      [ -n "$player" ] || continue
      if [ "$(playerctl -p "$player" status 2>/dev/null || true)" = "Playing" ]; then
        target="$player"
        break
      fi
    done < <(playerctl --list-all 2>/dev/null || true)

    if [ -n "$target" ]; then
      printf '%s\n' "$target" > "$state_file"
      exec playerctl --player="$target" "$@"
    fi

    if [ -f "$state_file" ]; then
      last_player=$(cat "$state_file" 2>/dev/null || true)
      if [ -n "$last_player" ] && playerctl --list-all 2>/dev/null | grep -Fxq "$last_player"; then
        exec playerctl --player="$last_player" "$@"
      fi
    fi

    exec playerctl "$@"
  '';
}
