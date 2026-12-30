{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  programs = {
    nix-index-database.comma.enable = true;
    nix-index = {
      enableBashIntegration = false;
      enableFishIntegration = false;
      enableZshIntegration = false;
    };
    compsize.enable = true;
  };

  environment = {
    shells = [ pkgs.brush ];

    systemPackages = [
      # core cli
      pkgs.brush
      pkgs.curl
      pkgs.wget
      pkgs.git
      pkgs.vim
      pkgs.fd
      pkgs.ripgrep
      pkgs.wl-clipboard
      pkgs.libnotify
      pkgs.android-tools

      # gaming & network
      pkgs.heroic
      pkgs.cloudflare-warp

      # agent clis
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.rtk
    ]
    ++ lib.optionals config.my.hardware.asus.enable [
      pkgs.myPkgs.perfmode
    ];

    pathsToLink = [ "/share/bash-completion" ];
  };
}
