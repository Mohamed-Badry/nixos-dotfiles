{
  writeShellApplication,
  yt-dlp,
}:
writeShellApplication {
  name = "yt-dlp";
  text = ''
    args=()
    expect_format=false
    after_dd=false
    for arg in "$@"; do
      if [ "$after_dd" = true ]; then
        args+=("$arg")
      elif [ "$expect_format" = true ]; then
        if [ "$arg" = "bestaudio" ]; then
          args+=("bestaudio/best")
        else
          args+=("$arg")
        fi
        expect_format=false
      elif [ "$arg" = "--" ]; then
        after_dd=true
        args+=("$arg")
      elif [ "$arg" = "--format" ] || [[ "$arg" =~ ^-[hUi46wcqsjJvFnxk]*f$ ]]; then
        expect_format=true
        args+=("$arg")
      elif [ "$arg" = "--format=bestaudio" ]; then
        args+=("--format=bestaudio/best")
      elif [[ "$arg" =~ ^(-[hUi46wcqsjJvFnxk]*f)bestaudio$ ]]; then
        args+=("''${BASH_REMATCH[1]}bestaudio/best")
      else
        args+=("$arg")
      fi
    done
    exec "${yt-dlp}/bin/yt-dlp" "''${args[@]}"
  '';
}
