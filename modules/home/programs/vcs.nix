{
  lib,
  username,
  fullName ? username,
  email ? null,
  ...
}:
let
  vcsUser = {
    name = fullName;
  }
  // lib.optionalAttrs (email != null) {
    inherit email;
  };
in
{
  programs = {
    git = {
      enable = true;
      settings = {
        user = vcsUser;
        init.defaultBranch = "main";
        core.editor = "hx";
        pull.rebase = true;
      };
    };

    jujutsu = {
      enable = true;
      settings = {
        user = vcsUser;
        ui = {
          default-command = "log";
          editor = "hx";
        };
        aliases = {
          cat = [
            "util"
            "exec"
            "--"
            "bash"
            "-c"
            ''
              orig=("$@")
              files=()
              while [ "$#" -gt 0 ]; do
                case "$1" in
                  -r=*|--revision=*)
                    ;;
                  -r|--revision|-R|--repository|-T|--template|--config|--config-file)
                    shift
                    ;;
                  -*)
                    ;;
                  *)
                    files+=("$1")
                    ;;
                esac
                shift
              done
              if [ "''${#files[@]}" -gt 0 ]; then
                jj file show "''${orig[@]}" | bat --file-name="''${files[-1]}"
              else
                jj file show "''${orig[@]}"
              fi
            ''
            ""
          ];
        };
      };
    };

    gh = {
      enable = true;
      settings = {
        git_protocol = "ssh";
        color_labels = "enabled";
        aliases = {
          co = "pr checkout";
          pv = "pr view";
        };
      };
    };
  };

  xdg.dataFile."bash-completion/completions/jj".text = ''
    # Load upstream dynamic jj bash completions, then extend them with the `jj cat` alias
    if command -v jj >/dev/null 2>&1; then
      eval "$(COMPLETE=bash jj)"

      _jj_complete_with_aliases() {
        if [[ "$COMP_CWORD" -ge 2 && "''${COMP_WORDS[1]:-}" == "cat" ]]; then
          local COMP_WORDS=("jj" "file" "show" "''${COMP_WORDS[@]:2}")
          local COMP_CWORD=$((COMP_CWORD + 1))
          _clap_complete_jj "$1" "$2" "$3"
        else
          _clap_complete_jj "$@"
        fi
      }

      complete -o nospace -o bashdefault -F _jj_complete_with_aliases jj
    fi
  '';
}
