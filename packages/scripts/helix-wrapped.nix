{
  writeShellApplication,
  symlinkJoin,
  coreutils,
  direnv,
  helix,
}:
let
  hxRunner = writeShellApplication {
    name = "hx";
    runtimeInputs = [
      coreutils
      direnv
    ];
    text = ''
      dir="$PWD"
      skip_next=false
      after_dd=false
      explicit_wd=false
      found_file=false

      resolve_target_dir() {
        local target="$1" candidate parent
        if [ -d "$target" ]; then
          dir="$target"
          return 0
        fi
        if [ -f "$target" ]; then
          dir="$(dirname -- "$target")"
          return 0
        fi
        candidate="$target"
        if [[ "$candidate" =~ ^(.+):[0-9]+(:[0-9]+)?$ ]]; then
          candidate="''${BASH_REMATCH[1]}"
          if [ -d "$candidate" ]; then
            dir="$candidate"
            return 0
          fi
          if [ -f "$candidate" ]; then
            dir="$(dirname -- "$candidate")"
            return 0
          fi
        fi
        parent="$(dirname -- "$candidate")"
        if [ -d "$parent" ]; then
          dir="$parent"
          return 0
        fi
        return 1
      }

      for arg in "$@"; do
        if [ "$skip_next" = "wd" ]; then
          if [ -d "$arg" ]; then
            dir="$arg"
            explicit_wd=true
          fi
          skip_next=false
          continue
        elif [ "$skip_next" = "health" ]; then
          skip_next=false
          if [[ "$arg" != -* ]]; then
            continue
          fi
        elif [ "$skip_next" = true ]; then
          skip_next=false
          continue
        fi

        if [ "$after_dd" = false ]; then
          if [[ "$arg" =~ ^\+[0-9]*$ ]] && [ ! -e "$arg" ]; then
            continue
          fi

          case "$arg" in
            --)
              after_dd=true
              continue
              ;;
            -w|--working-dir)
              skip_next="wd"
              continue
              ;;
            -c|--config|-g|--grammar|--log)
              skip_next=true
              continue
              ;;
            --health)
              skip_next="health"
              continue
              ;;
            -*)
              continue
              ;;
          esac
        fi

        if [ "$explicit_wd" = false ] && [ "$found_file" = false ]; then
          if resolve_target_dir "$arg"; then
            found_file=true
          fi
        fi
      done

      exec direnv exec "$dir" ${helix}/bin/hx "$@"
    '';
  };
in
symlinkJoin {
  name = "helix-wrapped-${helix.version}";
  paths = [ helix ];
  postBuild = ''
    rm -f "$out/bin/hx"
    ln -s "${hxRunner}/bin/hx" "$out/bin/hx"
  '';
}
