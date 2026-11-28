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

  xdg.configFile."fish/completions/jj.fish".text = ''
    # Load upstream vendor completions first so this override does not shadow built-in jj subcommands
    for dir in $fish_complete_path
      if test "$dir" != "$__fish_config_dir/completions" -a -f "$dir/jj.fish"
        source "$dir/jj.fish"
        break
      end
    end

    complete -c jj -n "__fish_use_subcommand" -f -a "cat" -d "Print file contents with syntax highlighting"
    complete -c jj -n "__fish_seen_subcommand_from cat" -s r -l revision -d "Revision to get file from" -r -f -a "(COMPLETE=fish jj -- jj file show -r "")"
  '';
}
