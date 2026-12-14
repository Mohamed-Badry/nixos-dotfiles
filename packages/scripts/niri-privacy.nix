{
  writeShellApplication,
  coreutils,
  gnugrep,
  libnotify,
  niri,
}:
writeShellApplication {
  name = "niri-privacy";
  runtimeInputs = [
    coreutils
    gnugrep
    libnotify
    niri
  ];
  text = ''
    action="''${1:-toggle}"
    quiet=false
    if [ "''${2:-}" = "--quiet" ] || [ "''${2:-}" = "-q" ]; then
      quiet=true
    fi

    config_dir="$HOME/.config/niri"
    config_file="$config_dir/privacy.kdl"
    mkdir -p "$config_dir"

    write_enabled() {
      cat <<'EOF' > "$config_file"
    // Managed by niri-privacy — do not edit manually
    window-rule {
        match app-id="vesktop"
        match app-id="zapfast"
        match app-id="(?i)mailspring"
        block-out-from "screencast"
    }

    window-rule {
        match app-id="vesktop" is-focused=false
        match app-id="zapfast" is-focused=false
        match app-id="(?i)mailspring" is-focused=false
        opacity 0.04
        background-effect {
            blur true
        }
    }
    EOF
    }

    write_disabled() {
      cat <<'EOF' > "$config_file"
    // Managed by niri-privacy — privacy mode disabled
    EOF
    }

    is_enabled() {
      [ -f "$config_file" ] && grep -q 'window-rule' "$config_file"
    }

    reload_niri() {
      niri msg action load-config-file 2>/dev/null || true
    }

    notify_state() {
      if [ "$quiet" = false ]; then
        notify-send \
          -u critical \
          -h string:category:system \
          -h string:x-canonical-private-synchronous:niri-privacy \
          -t 1500 \
          "Privacy Mode" \
          "$1" \
          2>/dev/null || true
      fi
    }

    case "$action" in
      init)
        write_enabled
        ;;
      on)
        write_enabled
        reload_niri
        notify_state "Enabled — comms obscured & hidden from screencasts"
        ;;
      off)
        write_disabled
        reload_niri
        notify_state "Disabled — comms visible"
        ;;
      toggle)
        if is_enabled; then
          write_disabled
          reload_niri
          notify_state "Disabled — comms visible"
        else
          write_enabled
          reload_niri
          notify_state "Enabled — comms obscured & hidden from screencasts"
        fi
        ;;
      status)
        if is_enabled; then
          echo "enabled"
        else
          echo "disabled"
        fi
        ;;
      *)
        echo "Usage: niri-privacy [toggle|on|off|init|status] [--quiet]" >&2
        exit 1
        ;;
    esac
  '';
}
