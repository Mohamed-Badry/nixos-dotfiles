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
      for arg in "$@"; do
        case "$arg" in
          --) break ;;
          -*) ;;
          *)
            [ -d "$arg" ] && dir="$arg"
            [ -f "$arg" ] && dir="$(dirname "$arg")"
            break
            ;;
        esac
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
