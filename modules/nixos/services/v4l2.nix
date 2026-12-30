{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.v4l-utils ];

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="video4linux", ATTR{index}=="0", RUN+="${pkgs.v4l-utils}/bin/v4l2-ctl -d $devnode -c power_line_frequency=1"
  '';

  powerManagement.resumeCommands = ''
    for sysdev in /sys/class/video4linux/video*; do
      [ -r "$sysdev/index" ] || continue
      read -r idx < "$sysdev/index" || continue
      if [ "$idx" = "0" ]; then
        dev="/dev/''${sysdev##*/}"
        [ -c "$dev" ] && ${pkgs.v4l-utils}/bin/v4l2-ctl -d "$dev" -c power_line_frequency=1 || true
      fi
    done
  '';
}
