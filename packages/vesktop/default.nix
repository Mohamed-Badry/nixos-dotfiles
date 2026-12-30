{
  vesktop,
  wrapRaiseOrRun,
  jq,
  coreutils,
  gawk,
}:
wrapRaiseOrRun {
  name = "vesktop";
  pkg = vesktop;
  raiseOrRunArgs = [ "--close" ];
  runtimeInputs = [
    coreutils
    jq
    gawk
  ];
  preExec = ''
    is_vesktop_running() {
      local lock_target pid
      [ -S "$HOME/.config/vesktop/SingletonSocket" ] || return 1
      lock_target=$(readlink "$HOME/.config/vesktop/SingletonLock" 2>/dev/null || true)
      pid="''${lock_target##*-}"
      [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null
    }

    if ! is_vesktop_running; then
      CONFIG_DIR="$HOME/.config/vesktop/settings"
      CONFIG="$CONFIG_DIR/settings.json"
      QUICK_CSS="$CONFIG_DIR/quickCss.css"

      mkdir -p "$CONFIG_DIR"

      BIRTH=$(stat -c %W / 2>/dev/null || true)
      if [[ ! "$BIRTH" =~ ^[1-9][0-9]*$ ]]; then
        BIRTH=1784085207
      fi
      START_MS=$((BIRTH * 1000))

      config_tmp=""
      css_tmp=$(mktemp "$CONFIG_DIR/quickCss.css.XXXXXX")
      css_clean=""
      trap 'rm -f ''${config_tmp:+"$config_tmp"} "$css_tmp" ''${css_clean:+"$css_clean"}' EXIT

      apply_vesktop_jq() {
        jq \
          --argjson start "$START_MS" \
          '.useQuickCss = true
          | .plugins.CustomRPC = (.plugins.CustomRPC // {}) * {
            "enabled": true,
            "enablePresence": true,
            "type": 0,
            "appID": "1342654397354676316",
            "appName": "NixOS",
            "details": "flake.nix",
            "state": "",
            "imageBig": "https://avatars.githubusercontent.com/u/487568",
            "imageBigURL": "https://nixos.org",
            "imageBigTooltip": "NixOS",
            "timestampMode": 3,
            "startTime": $start
          }' "$@"
      }

      if [ ! -s "$CONFIG" ]; then
        config_tmp=$(mktemp "$CONFIG_DIR/settings.json.XXXXXX")
        printf '%s\n' '{"plugins":{}}' | apply_vesktop_jq > "$config_tmp"
        chmod 0644 "$config_tmp"
        mv -f "$config_tmp" "$CONFIG"
        config_tmp=""
      elif jq -e 'type == "object"' "$CONFIG" >/dev/null 2>&1; then
        config_tmp=$(mktemp "$CONFIG_DIR/settings.json.XXXXXX")
        apply_vesktop_jq "$CONFIG" > "$config_tmp"
        chmod 0644 "$config_tmp"
        mv -f "$config_tmp" "$CONFIG"
        config_tmp=""
      else
        echo "vesktop wrapper: $CONFIG is not a valid JSON object; leaving untouched" >&2
      fi

      if [ -f "$QUICK_CSS" ]; then
        awk '
          /\/\* vesktop-font-fallback:start \*\// { skip = 1; next }
          /\/\* vesktop-font-fallback:end \*\// { skip = 0; next }
          !skip { print }
        ' "$QUICK_CSS" > "$css_tmp"
        # Collapse trailing blank lines left behind when stripping an older block.
        css_clean=$(mktemp "$CONFIG_DIR/quickCss.clean.XXXXXX")
        awk '{ lines[NR] = $0 } /[^[:space:]]/ { last = NR } END { for (i = 1; i <= last; i++) print lines[i] }' \
          "$css_tmp" > "$css_clean"
        mv -f "$css_clean" "$css_tmp"
      else
        : > "$css_tmp"
      fi

      printf '%s\n' \
        '/* vesktop-font-fallback:start */' \
        ':root body {' \
        "  --font: 'figtree';" \
        '}' \
        '/* vesktop-font-fallback:end */' >> "$css_tmp"
      chmod 0644 "$css_tmp"
      mv -f "$css_tmp" "$QUICK_CSS"
      trap - EXIT
    fi
  '';
}
