{
  writeShellApplication,
  coreutils,
  gnugrep,
  libnotify,
  niri,
}:
writeShellApplication {
  name = "niri-center";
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

    config_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/niri"
    config_file="$config_dir/center.kdl"
    mkdir -p "$config_dir"

    write_atomic() {
      local tmp
      tmp="$(mktemp "$config_dir/center.kdl.XXXXXX")"
      trap 'rm -f "$tmp"' RETURN
      cat > "$tmp"
      chmod 0644 "$tmp"
      mv -f "$tmp" "$config_file"
      trap - RETURN
    }

    write_enabled() {
      write_atomic <<'EOF'
    // Managed by niri-center — do not edit manually
    layout {
        always-center-single-column
        center-focused-column "always"
    }
    EOF
    }

    write_disabled() {
      write_atomic <<'EOF'
    // Managed by niri-center — center lock disabled
    layout {
        center-focused-column "never"
    }
    EOF
    }

    is_enabled() {
      [ -f "$config_file" ] && grep -q 'always-center-single-column' "$config_file"
    }

    reload_niri() {
      niri msg action load-config-file 2>/dev/null || true
    }

    notify_state() {
      if [ "$quiet" = false ]; then
        notify-send \
          -u critical \
          -h string:category:system \
          -h string:x-canonical-private-synchronous:niri-center \
          -t 1500 \
          "Center Mode" \
          "$1" \
          2>/dev/null || true
      fi
    }

    enable_mode() {
      write_enabled
      reload_niri
      niri msg action center-column 2>/dev/null || true
      notify_state "Enabled — focused column locked to center"
    }

    disable_mode() {
      write_disabled
      reload_niri
      notify_state "Disabled — columns unlocked from center"
    }

    case "$action" in
      init)
        write_disabled
        ;;
      on)
        enable_mode
        ;;
      off)
        disable_mode
        ;;
      toggle)
        if is_enabled; then
          disable_mode
        else
          enable_mode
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
        echo "Usage: niri-center [toggle|on|off|init|status] [--quiet]" >&2
        exit 1
        ;;
    esac
  '';
}
