{
  config,
  lib,
  pkgs,
  ...
}:
let
  agyHooksJson = builtins.toJSON {
    PreToolUse = [
      {
        matcher = "ask_question";
        hooks = [
          {
            type = "command";
            command = "zellij-agent agy-waiting";
            timeout = 5;
          }
        ];
      }
    ];
    Stop = [
      {
        type = "command";
        command = "zellij-agent agy-stop";
        timeout = 5;
      }
    ];
  };
in
{
  home = {
    packages = [
      pkgs.myPkgs.zellij-agent
    ];

    # Register Zellij notification hooks for agy and opencode without clobbering existing JSON settings
    activation.installAgentHooks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      jq_bin="${pkgs.jq}/bin/jq"

      merge_json() {
        local target="$1" fallback="$2" tmp
        shift 2
        mkdir -p "$(dirname "$target")"
        tmp="$(mktemp "$target.XXXXXX")"
        if [ -f "$target" ] && "$jq_bin" -e 'type == "object"' "$target" >/dev/null 2>&1; then
          "$jq_bin" "$@" "$target" >"$tmp"
        else
          printf '%s\n' "$fallback" | "$jq_bin" "$@" >"$tmp"
        fi
        mv -f "$tmp" "$target"
      }

      merge_json "$HOME/.config/opencode/cli.json" \
        '{"$schema":"https://opencode.ai/v2/cli.json"}' \
        '.plugins = ((.plugins // []) | if index("./zellij-agent") then . else . + ["./zellij-agent"] end)'

      merge_json "$HOME/.gemini/config/hooks.json" \
        '{}' \
        --argjson hook ${lib.escapeShellArg agyHooksJson} \
        '.["zellij-agent"] = $hook'
    '';
  };

  xdg.configFile."opencode/zellij-agent/tui.js".source =
    config.lib.my.dotfile "opencode/zellij-agent/tui.js";
}
