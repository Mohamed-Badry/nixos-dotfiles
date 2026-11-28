{ writeShellApplication }:
writeShellApplication {
  name = "launch-zen-vesktop";
  text = ''
    zen &
    vesktop &
  '';
}
