{
  config,
  osConfig,
  pkgs,
  ...
}:
let
  inherit (osConfig.my) terminal;
in
{
  programs = {
    helix = {
      enable = true;
      package = pkgs.myPkgs.helix-wrapped;
    };
    zellij.enable = true;
    wezterm.enable = true;
  };

  home = {
    sessionVariables = {
      TERMINAL = terminal.command;
    };

    packages = [
      pkgs.myPkgs.jj-status
    ];
  };

  xdg = {
    terminal-exec = {
      enable = true;
      settings = {
        default = [ terminal.desktopId ];
      };
    };

    configFile = {
      "wezterm/wezterm.lua".source = config.lib.my.dotfile "terminal/wezterm/wezterm.lua";

      "helix/config.toml".source = ../../../config/terminal/helix/config.toml;
      "helix/languages.toml".source = ../../../config/terminal/helix/languages.toml;
      "helix/themes/cosmic_red.toml".source = ../../../config/terminal/helix/themes/cosmic_red.toml;

      "zellij/config.kdl".source = config.lib.my.dotfile "terminal/zellij/config.kdl";
      "zellij/themes".source = config.lib.my.dotfile "terminal/zellij/themes";
      "zellij/layouts".source = config.lib.my.dotfile "terminal/zellij/layouts";
      "zellij/plugins/zjstatus.wasm".source = pkgs.zellijPlugins.zjstatus;
      "zellij/plugins/zellij-autolock.wasm".source = pkgs.fetchurl {
        url = "https://github.com/fresh2dev/zellij-autolock/releases/download/0.3.0/zellij-autolock.wasm";
        hash = "sha256-IX4HG3hZge/aSAsnnRqY6G2iGXHPC8ft1F+LfGNZqwI=";
      };
      "zellij/plugins/zellij-attention.wasm".source = pkgs.fetchurl {
        url = "https://github.com/KiryuuLight/zellij-attention/releases/download/v0.3.1/zellij-attention.wasm";
        hash = "sha256-QgkzerYacxRI7HMzYvPvaZqQW7tcARKpOm1hY2D9ci8=";
      };
    };
  };
}
