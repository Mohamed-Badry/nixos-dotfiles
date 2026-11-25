{
  pkgs,
  symlinkJoin,
}:
let
  hxRunner = pkgs.writeShellApplication {
    name = "hx";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.direnv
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
      exec direnv exec "$dir" ${pkgs.helix}/bin/hx "$@"
    '';
  };
in
symlinkJoin {
  name = "helix-wrapped-${pkgs.helix.version}";
  paths = [ pkgs.helix ];
  postBuild = ''
    rm -f "$out/bin/hx"
    ln -s "${hxRunner}/bin/hx" "$out/bin/hx"
  '';
}
