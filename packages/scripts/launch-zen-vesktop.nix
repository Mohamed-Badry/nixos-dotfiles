{
  writeShellApplication,
  jq,
  niri,
}:
writeShellApplication {
  name = "launch-zen-vesktop";
  runtimeInputs = [
    jq
    niri
  ];
  text = ''
    windows="$(niri msg -j windows 2>/dev/null || printf '[]')"

    zen_id="$(printf '%s' "$windows" | jq -r '
      ([.[] | select((.app_id // "" | ascii_downcase) == "zen" and (.title // "") != "Picture-in-Picture")]
       + [.[] | select((.app_id // "" | ascii_downcase) == "zen")])
      | first.id // empty
    ')"
    vesktop_id="$(printf '%s' "$windows" | jq -r '[.[] | select((.app_id // "" | ascii_downcase) == "vesktop")] | first.id // empty')"

    if [ -z "$zen_id" ]; then
      zen </dev/null >/dev/null 2>&1 &
    fi

    if [ -z "$vesktop_id" ]; then
      vesktop </dev/null >/dev/null 2>&1 &
    fi

    if [ -n "$zen_id" ] && [ -n "$vesktop_id" ]; then
      niri msg action focus-window --id "$zen_id" >/dev/null 2>&1 || true
    fi
  '';
}
