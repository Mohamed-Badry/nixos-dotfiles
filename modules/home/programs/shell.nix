{
  config,
  lib,
  ...
}:
{
  home.file = {
    ".inputrc".source = ../../../config/shell/inputrc;

    # Brush-specific interactive settings (sourced automatically after ~/.bashrc).
    # Reedline already accepts full history hints at EOL on Right / Ctrl+F and
    # word-by-word on Alt+F / Alt+Right / Ctrl+Right without overriding mid-line
    # movement. Keep Brush-only overrides here so standard Bash stays clean.
    ".brushrc".text = ''
      # Brush-only interactive overrides go here (sourced after ~/.bashrc).
    '';
  };

  programs = {
    bash = {
      enable = true;
      enableCompletion = true;
      historyControl = [
        "erasedups"
        "ignoredups"
        "ignorespace"
      ];
      historySize = 10000;
      historyFileSize = 50000;
      shellOptions = [
        "autocd"
        "cdspell"
        "dirspell"
        "globstar"
        "histappend"
        "checkwinsize"
        "extglob"
      ];
      shellAliases = {
        edit = "hx";
        shx = "sudoedit";
        zj = "zellij";
        cat = "bat --no-pager";
        ls = "eza --icons=always";
        ll = "eza -alF --icons=always";
        la = "eza -a --icons=always";
        tree = "eza --tree --icons=always";
        rm = "rm -iv";
        cp = "cp -i";
        mv = "mv -i";
        open = "xdg-open";
        dopen = "detach xdg-open";
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        "....." = "cd ../../../..";
        "cd.." = "cd ..";
        bd = "cd \"$OLDPWD\"";
        p = "ps aux | rg";
        opencode = "opencode2";
      };
      initExtra = ''
        export LS_COLORS="''${LS_COLORS:+$LS_COLORS:}ow=01;34:tw=01;34:"

        export BUN_INSTALL="$HOME/.bun"
        for _dir in "$HOME/.local/bin" "$BUN_INSTALL/bin"; do
          case ":$PATH:" in
            *":$_dir:"*) ;;
            *) export PATH="$PATH:$_dir" ;;
          esac
        done
        unset _dir

        # Load Noctalia dynamic fzf theme if present
        if [[ -f "$HOME/.config/fzf/themes/noctalia.sh" ]]; then
          source "$HOME/.config/fzf/themes/noctalia.sh"
        fi

        # Launch a command detached from the terminal
        detach() {
          setsid -f "$@" >/dev/null 2>&1
        }

        # Copy/move/mkdir and jump into destination directory
        cpg() {
          if [[ -d "$2" ]]; then
            cp -- "$1" "$2" && builtin cd -- "$2"
          else
            cp -- "$1" "$2"
          fi
        }

        mvg() {
          if [[ -d "$2" ]]; then
            mv -- "$1" "$2" && builtin cd -- "$2"
          else
            mv -- "$1" "$2"
          fi
        }

        mkdirg() {
          mkdir -p -- "$1" && builtin cd -- "$1"
        }

        # Ascend N parent directories (default 1)
        up() {
          local n="''${1:-1}"
          local d=""
          local i
          for ((i = 0; i < n; i++)); do
            d+="../"
          done
          builtin cd -- "''${d:-..}"
        }

        # Let Brush's native terminal-shell-integration handle OSC 133 semantic zones
        # without duplicating them in WezTerm's shell integration script.
        if [[ -n "''${BRUSH_VERSION:-}" ]]; then
          export WEZTERM_SHELL_SKIP_SEMANTIC_ZONES=1
        fi

        # Alt+S to toggle leading sudo while preserving cursor position
        # (pulls the previous command from history when pressed on an empty line)
        __toggle_sudo() {
          if [[ -z "$READLINE_LINE" ]]; then
            local last
            last="$(history 1)"
            last="''${last#"''${last%%[![:space:]]*}"}"
            last="''${last#*[[:space:]]}"
            last="''${last#"''${last%%[![:space:]]*}"}"
            [[ -n "$last" ]] || return
            READLINE_LINE="$last"
            READLINE_POINT=''${#READLINE_LINE}
          fi
          if [[ "$READLINE_LINE" == "sudo "* ]]; then
            READLINE_LINE="''${READLINE_LINE#sudo }"
            READLINE_POINT=$(( READLINE_POINT > 5 ? READLINE_POINT - 5 : 0 ))
          else
            READLINE_LINE="sudo $READLINE_LINE"
            READLINE_POINT=$(( READLINE_POINT + 5 ))
          fi
        }
        bind -x '"\es": __toggle_sudo'

        # Ctrl+L: recompute Starship prompt width first, then hide cursor and clear screen
        # right before Brush repaints (single shortcut, no top-left cursor blink)
        __clear_and_redraw() {
          local _sz
          if _sz="$(stty size </dev/tty 2>/dev/null)" && [[ -n "$_sz" ]]; then
            read -r LINES COLUMNS <<< "$_sz"
          fi
          if declare -F starship_precmd >/dev/null 2>&1; then
            starship_precmd
          fi
          printf '\033[?25l\033[H\033[2J' >/dev/tty
        }
        bind -x '"\C-l": __clear_and_redraw'

        # Alt+T: fuzzy file/folder picker with live eza folder listing & bat file preview
        # (plain Tab stays on Brush's native interactive completion menu)
        __sk_complete_path() {
          command -v sk >/dev/null 2>&1 || return

          local before="''${READLINE_LINE:0:READLINE_POINT}"
          local after="''${READLINE_LINE:READLINE_POINT}"
          local prefix token cmd base_dir display_prefix query search_dir
          local fd_args=(--hidden --exclude .git --exclude .cache --exclude node_modules --exclude target --color=always)

          if [[ -z "$before" || "$before" == *[[:space:]] ]]; then
            token=""
            prefix="$before"
          else
            token="''${before##*[[:space:]]}"
            prefix="''${before:0:''${#before}-''${#token}}"
          fi

          cmd="''${before#"''${before%%[![:space:]]*}"}"
          cmd="''${cmd%%[[:space:]]*}"
          case "$cmd" in
            cd|pushd|rmdir|mkdirg|z|zi)
              fd_args+=(--type d)
              ;;
          esac

          if [[ "$token" == "~" ]]; then
            display_prefix="~/"
            query=""
            base_dir="~/"
          elif [[ "$token" == */* ]]; then
            display_prefix="''${token%/*}/"
            query="''${token##*/}"
            base_dir="$display_prefix"
          else
            display_prefix=""
            query="$token"
            base_dir="."
          fi

          if [[ "$base_dir" == "~/"* ]]; then
            search_dir="$HOME/''${base_dir#~/}"
          else
            search_dir="$base_dir"
          fi

          if [[ ! -d "$search_dir" ]]; then
            search_dir="."
            display_prefix=""
            query="$token"
          fi

          local selected
          selected="$(
            (cd -- "$search_dir" 2>/dev/null && fd "''${fd_args[@]}" .) |
              __SK_BASE="$search_dir" sk --height 45% --reverse --ansi --query "$query" \
                --preview 'p="$__SK_BASE/"{}; if [ -d "$p" ]; then eza --icons=always --color=always -la --group-directories-first "$p"; else bat --color=always --style=numbers --line-range=:80 "$p" 2>/dev/null || cat "$p"; fi' \
                --preview-window 'right:50%'
          )" || return

          [[ -n "$selected" ]] || return
          selected="''${selected#./}"

          local full_path="''${display_prefix}''${selected}"
          if [[ -d "''${search_dir%/}/''${selected}" && "$full_path" != */ ]]; then
            full_path="''${full_path}/"
          fi

          local inserted="$full_path"
          if [[ "$full_path" == *[^a-zA-Z0-9._/~+-]* ]]; then
            if [[ "$full_path" == "~/"* ]]; then
              inserted="~/$(printf '%q' "''${full_path#~/}")"
            else
              inserted="$(printf '%q' "$full_path")"
            fi
          fi

          READLINE_LINE="''${prefix}''${inserted}''${after}"
          READLINE_POINT=$(( ''${#prefix} + ''${#inserted} ))
        }
        bind -x '"\et": __sk_complete_path'

        # Alt+C: fuzzy directory jump (with live eza file preview)
        __sk_cd() {
          command -v sk >/dev/null 2>&1 || return
          local dir
          dir="$(
            fd --type d --hidden --exclude .git --exclude .cache --exclude node_modules --exclude target --color=always . |
              sk --height 45% --reverse --ansi \
                --preview 'eza --icons=always --color=always -la --group-directories-first {}' \
                --preview-window 'right:50%'
          )" || return
          [[ -n "$dir" ]] || return
          builtin cd -- "$dir" || return
          __on_pwd_change
          if declare -F starship_precmd >/dev/null 2>&1; then
            starship_precmd
          fi
        }
        bind -x '"\ec": __sk_cd'

        # Ensure native Tab completes files & folders cleanly on custom aliases/functions
        complete -o default -o bashdefault edit shx open dopen cpg mvg mkdirg ls ll la tree cat

        # Auto-list directory contents after any directory change (cd, z, y, up, autocd, ..)
        __last_pwd="$PWD"
        __on_pwd_change() {
          if [[ "$PWD" != "$__last_pwd" ]]; then
            __last_pwd="$PWD"
            eza --icons=always
          fi
        }
        if [[ "''${PROMPT_COMMAND:-}" != *"__on_pwd_change"* ]]; then
          PROMPT_COMMAND="''${PROMPT_COMMAND:+$PROMPT_COMMAND; }__on_pwd_change"
        fi
      '';
    };

    bat.enable = true;
    eza = {
      enable = true;
      git = true;
      icons = "auto";
    };
    zoxide = {
      enable = true;
      enableBashIntegration = true;
    };
    yazi = {
      enable = true;
      enableBashIntegration = true;
    };
    starship = {
      enable = true;
      enableBashIntegration = true;
    };
    fastfetch.enable = true;
    direnv = {
      enable = true;
      enableBashIntegration = true;
      silent = true;
      nix-direnv.enable = true;
      config = {
        global = {
          hide_env_diff = true;
        };
      };
    };
  };

  home.activation.setupStarshipConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.config"
    rm -f "$HOME/.config/starship.toml"
    cp -f ${../../../config/terminal/starship.toml} "$HOME/.config/starship.toml"
    chmod 0644 "$HOME/.config/starship.toml"
  '';

  xdg.configFile = {
    "fastfetch/config.jsonc".source = config.lib.my.dotfile "fastfetch/config.jsonc";

    # Native Brush TOML configuration: live syntax highlighting, WezTerm OSC 133
    # shell integration, and zsh-style precmd/preexec hooks.
    "brush/config.toml".text = ''
      [ui]
      syntax-highlighting = true

      [experimental]
      terminal-shell-integration = true
      zsh-hooks = true
    '';
  };
}
