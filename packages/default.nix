{ pkgs }:
let
  inherit (pkgs) callPackage;
  qylock = callPackage ./qylock.nix { };
  raise-or-run = callPackage ./scripts/raise-or-run.nix { };
  pkgLib = callPackage ./lib.nix { inherit raise-or-run; };
  inherit (pkgLib) mkFocusScript wrapRaiseOrRun;
in
{
  inherit raise-or-run;
  plymouth-theme = callPackage ./plymouth-theme.nix { };
  qylock-lock = qylock.lock;
  qylock-sddm-theme = qylock.sddmTheme;
  perfmode = callPackage ./perfmode { };
  mailspring-wrapped = callPackage ./mailspring { inherit wrapRaiseOrRun; };
  launch-zen-vesktop = callPackage ./scripts/launch-zen-vesktop.nix { };
  smart-playerctl = callPackage ./scripts/smart-playerctl.nix { };
  toggle-scratchpad = mkFocusScript {
    name = "toggle-scratchpad";
    appId = "scratchpad";
    extraArgs = [ "--close" ];
    preExec = ''cd "$HOME/dotfiles" 2>/dev/null || true'';
    command = [
      "${pkgs.wezterm}/bin/wezterm"
      "start"
      "--cwd"
      "."
      "--class"
      "scratchpad"
      "--"
      "${pkgs.zellij}/bin/zellij"
      "--layout"
      "dev"
      "attach"
      "-c"
      "scratchpad"
    ];
  };
  obs-toggle-record = callPackage ./scripts/obs-toggle-record.nix { };
  mic-calibrate = callPackage ./scripts/mic-calibrate.nix { };
  jj-status = callPackage ./scripts/jj-status.nix { };
  zellij-agent = callPackage ./scripts/zellij-agent.nix { };
  helix-wrapped = callPackage ./scripts/helix-wrapped.nix { };
  yt-dlp-wrapped = callPackage ./scripts/yt-dlp-wrapped.nix { };
  asus-control = callPackage ./scripts/asus { };
  niri-maximize-or-unfloat = callPackage ./scripts/niri-maximize-or-unfloat.nix { };
  screenshot-snip = callPackage ./scripts/screenshot-snip.nix { };
  zapfast = callPackage ./zapfast { inherit raise-or-run; };
  autostart-apps = callPackage ./scripts/autostart-apps.nix { };
  vesktop-wrapped = callPackage ./vesktop { inherit wrapRaiseOrRun; };
  focus-zen = mkFocusScript {
    name = "focus-zen";
    appId = "zen";
    command = [ "zen" ];
  };
  focus-mail = mkFocusScript {
    name = "focus-mail";
    appId = "mailspring";
    command = [ "mailspring" ];
  };
}
