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

  gitSigningConfig = {
    gpg.format = "ssh";
    user.signingkey = "~/.ssh/id_ed25519.pub";
    commit.gpgsign = true;
    tag.gpgsign = true;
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
      # Only auto-sign repos with a GitHub remote so repos on other hosts
      # are never signed by the main key.
      includes = [
        {
          condition = "hasconfig:remote.*.url:git@github.com:*/**";
          contents = gitSigningConfig;
        }
        {
          condition = "hasconfig:remote.*.url:ssh://git@github.com/**";
          contents = gitSigningConfig;
        }
        {
          condition = "hasconfig:remote.*.url:https://github.com/**";
          contents = gitSigningConfig;
        }
      ];
    };

    jujutsu = {
      enable = true;
      settings = {
        user = vcsUser;
        ui = {
          default-command = "log";
          editor = "hx";
        };
        signing = {
          behavior = "drop";
          backend = "ssh";
          key = "~/.ssh/id_ed25519.pub";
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
      }
      // lib.optionalAttrs (email != null) {
        # Sign on push only for commits authored with the main flake email,
        # so repos with an overridden local user.email are never signed by
        # the main key.
        revsets.git-sign-on-push = ''~signed() & author_email(exact-i:"${email}")'';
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
