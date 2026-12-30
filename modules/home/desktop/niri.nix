{
  osConfig,
  pkgs,
  inputs,
  lib,
  ...
}:
{
  home = {
    packages = [
      # compositor tools
      pkgs.brightnessctl
      pkgs.hyprpicker
      pkgs.jq
      pkgs.playerctl
      inputs.niri-float-sticky.packages.${pkgs.stdenv.hostPlatform.system}.default

      # niri scripts
      pkgs.myPkgs.autostart-apps
      pkgs.myPkgs.focus-zen
      pkgs.myPkgs.niri-center
      pkgs.myPkgs.niri-maximize-or-unfloat
      pkgs.myPkgs.niri-privacy
      pkgs.myPkgs.raise-or-run
      pkgs.myPkgs.screenshot-snip
      pkgs.myPkgs.smart-playerctl
      pkgs.myPkgs.toggle-scratchpad
    ]
    ++ lib.optionals osConfig.my.hardware.asus.enable [
      # asus controls
      pkgs.myPkgs.asus-control
    ];

    activation = {
      seedNiriNoctaliaKdl = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -f "$HOME/.config/niri/noctalia.kdl" ]; then
          run mkdir -p "$HOME/.config/niri"
          run touch "$HOME/.config/niri/noctalia.kdl"
        fi
      '';

      seedNiriCenterKdl = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -f "$HOME/.config/niri/center.kdl" ]; then
          run ${pkgs.myPkgs.niri-center}/bin/niri-center init
        fi
      '';

      seedNiriPrivacyKdl = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -f "$HOME/.config/niri/privacy.kdl" ]; then
          run ${pkgs.myPkgs.niri-privacy}/bin/niri-privacy init
        fi
      '';
    };
  };

  xdg.configFile = {
    "niri/config.kdl".source = ./niri/config.kdl;
    "niri/theme.kdl".source = ./niri/theme.kdl;
    "niri/animations.kdl".source = ./niri/animations.kdl;
    "niri/binds.kdl".source = ./niri/binds.kdl;
  };
}
