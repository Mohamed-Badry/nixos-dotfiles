{
  writeShellApplication,
  jq,
  niri,
}:
writeShellApplication {
  name = "niri-maximize-or-unfloat";
  runtimeInputs = [
    jq
    niri
  ];
  text = ''
    if niri msg -j windows | jq -e '.[] | select(.is_focused) | .is_floating' >/dev/null; then
      niri msg action toggle-window-floating
    fi
    exec niri msg action maximize-column
  '';
}
