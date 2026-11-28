{
  writeShellApplication,
  coreutils,
  grim,
  satty,
  slurp,
  wl-clipboard,
}:
writeShellApplication {
  name = "screenshot-snip";
  runtimeInputs = [
    coreutils
    grim
    satty
    slurp
    wl-clipboard
  ];
  text = ''
    mode="''${1:-copy}"
    region=$(slurp) || exit 0
    case "$mode" in
      copy)
        grim -g "$region" - | wl-copy
        ;;
      annotate)
        dir="$HOME/Pictures/Screenshots/$(date +%Y-%m)"
        mkdir -p "$dir"
        grim -g "$region" - | satty --filename - --fullscreen --output-filename "$dir/satty-$(date +%Y%m%d-%H%M%S).png"
        ;;
      *)
        echo "Usage: screenshot-snip [copy|annotate]" >&2
        exit 2
        ;;
    esac
  '';
}
