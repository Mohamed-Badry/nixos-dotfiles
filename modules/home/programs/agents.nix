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

      mkdir -p "$HOME/.config/opencode"
      oc_cli="$HOME/.config/opencode/cli.json"
      if [ -f "$oc_cli" ] && "$jq_bin" -e 'type == "object"' "$oc_cli" >/dev/null 2>&1; then
        oc_tmp="$(mktemp "$HOME/.config/opencode/cli.json.XXXXXX")"
        "$jq_bin" '.plugins = ((.plugins // []) | if index("./zellij-agent") then . else . + ["./zellij-agent"] end)' "$oc_cli" >"$oc_tmp"
        mv -f "$oc_tmp" "$oc_cli"
      else
        printf '%s\n' '{"$schema":"https://opencode.ai/v2/cli.json","plugins":["./zellij-agent"]}' >"$oc_cli"
      fi

      mkdir -p "$HOME/.gemini/config"
      agy_hooks="$HOME/.gemini/config/hooks.json"
      if [ -f "$agy_hooks" ] && "$jq_bin" -e 'type == "object"' "$agy_hooks" >/dev/null 2>&1; then
        agy_tmp="$(mktemp "$HOME/.gemini/config/hooks.json.XXXXXX")"
        "$jq_bin" --argjson hook ${lib.escapeShellArg agyHooksJson} '.["zellij-agent"] = $hook' "$agy_hooks" >"$agy_tmp"
        mv -f "$agy_tmp" "$agy_hooks"
      else
        "$jq_bin" -n --argjson hook ${lib.escapeShellArg agyHooksJson} '{ "zellij-agent": $hook }' >"$agy_hooks"
      fi
    '';
  };

  xdg.configFile."opencode/zellij-agent/tui.js".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/opencode/zellij-agent/tui.js";
}
