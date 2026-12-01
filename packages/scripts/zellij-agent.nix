{
  writeShellApplication,
  brush,
  coreutils,
  direnv,
  jq,
  libnotify,
}:
writeShellApplication {
  name = "zellij-agent";
  runtimeInputs = [
    brush
    coreutils
    direnv
    jq
    libnotify
  ];
  text = ''
    set -euo pipefail

    send_alert() {
      local state="$1" agent="$2" summary="$3" cwd="''${4:-$PWD}"

      if [ -n "''${ZELLIJ_PANE_ID:-}" ] && command -v zellij >/dev/null 2>&1; then
        zellij pipe --name "zellij-attention::''${state}::''${ZELLIJ_PANE_ID}" >/dev/null 2>&1 || true
      fi

      local focused=""
      if command -v niri >/dev/null 2>&1; then
        focused="$(niri msg -j focused-window 2>/dev/null | jq -r '.app_id // empty' 2>/dev/null || true)"
      fi
      case "$focused" in
        org.wezfurlong.wezterm|scratchpad) return 0 ;;
      esac

      local label="Agent"
      case "$agent" in
        agy) label="Antigravity" ;;
        opencode) label="OpenCode" ;;
      esac

      local body
      body="$(basename "$cwd")"
      [ -n "''${ZELLIJ_SESSION_NAME:-}" ] && body="''${body} (zellij: ''${ZELLIJ_SESSION_NAME})"
      notify-send -a "$label" -u normal "$summary" "$body" >/dev/null 2>&1 || true
    }

    case "''${1:-}" in
      resurrect)
        cmd="''${RESURRECT_COMMAND:-}"
        [ -z "$cmd" ] && exit 0
        base="$(basename "''${cmd%% *}")"
        case "$base" in
          zellij-agent) printf '%s\n' "$cmd" ;;
          zellij-resume-agent) printf '%s\n' "''${cmd/zellij-resume-agent /zellij-agent resume }" ;;
          agy|.agy-wrapped|antigravity|antigravity-cli|.antigravity-cli-wrapped)
            printf '%s\n' "zellij-agent resume agy" ;;
          opencode|opencode2|.opencode-wrapped|.opencode2-wrapped)
            printf '%s\n' "zellij-agent resume opencode" ;;
          brush|fish)
            case "$cmd" in
              *"-- agy"*|*"\"--\" \"agy\""*) printf '%s\n' "zellij-agent resume agy" ;;
              *"-- opencode"*|*"\"--\" \"opencode"*) printf '%s\n' "zellij-agent resume opencode" ;;
              *) printf '%s\n' "$cmd" ;;
            esac ;;
          *) printf '%s\n' "$cmd" ;;
        esac
        ;;
      resume)
        agent="''${2:-}"
        case "$agent" in
          agy) cmd=(agy --continue) ;;
          opencode) cmd=(opencode2 --continue) ;;
          *) echo "zellij-agent resume: expected agy or opencode" >&2; exit 2 ;;
        esac
        real_cwd="$(pwd -P)"
        cd "$real_cwd"
        export PWD="$real_cwd"
        export BUN_INSTALL="$HOME/.bun"
        export PATH="$BUN_INSTALL/bin:$HOME/.local/bin:$PATH"
        direnv exec . "''${cmd[@]}" || true
        exec brush
        ;;
      notify)
        send_alert "''${2:-completed}" "''${3:-agent}" "''${4:-Agent update}" "''${5:-$PWD}"
        ;;
      agy-waiting)
        payload="$(cat || true)"
        cwd="$(jq -r '.cwd // .workspacePaths[0] // empty' <<<"$payload" 2>/dev/null || true)"
        send_alert "waiting" "agy" "Antigravity needs your input" "''${cwd:-$PWD}"
        printf '{}\n'
        ;;
      agy-stop)
        payload="$(cat || true)"
        cwd="$(jq -r '.cwd // .workspacePaths[0] // empty' <<<"$payload" 2>/dev/null || true)"
        reason="$(jq -r '.terminationReason // empty' <<<"$payload" 2>/dev/null || true)"
        idle="$(jq -r 'if has("fullyIdle") then (.fullyIdle | tostring) else "true" end' <<<"$payload" 2>/dev/null || echo "true")"
        if [ "$reason" != "USER_CANCELED" ] && [ "$idle" = "true" ]; then
          if [ "$reason" = "ERROR" ]; then
            send_alert "waiting" "agy" "Antigravity stopped with an error" "''${cwd:-$PWD}"
          else
            send_alert "completed" "agy" "Antigravity finished" "''${cwd:-$PWD}"
          fi
        fi
        printf '{}\n'
        ;;
      *)
        echo "Usage: zellij-agent <resurrect|resume|notify|agy-waiting|agy-stop>" >&2
        exit 2
        ;;
    esac
  '';
}
