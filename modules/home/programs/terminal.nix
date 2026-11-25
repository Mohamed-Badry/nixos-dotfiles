{
  config,
  pkgs,
  ...
}:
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
      TERMINAL = "wezterm";
    };

    packages = [
      pkgs.myPkgs.jj-status
    ];
  };

  xdg = {
    terminal-exec = {
      enable = true;
      settings = {
        default = [ "org.wezfurlong.wezterm.desktop" ];
      };
    };

    configFile = {
      "wezterm/wezterm.lua".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/terminal/wezterm/wezterm.lua";

      "helix/config.toml".source = ../../../config/terminal/helix/config.toml;
      "helix/languages.toml".source = ../../../config/terminal/helix/languages.toml;
      "helix/themes/cosmic_red.toml".source = ../../../config/terminal/helix/themes/cosmic_red.toml;

      "zellij/config.kdl".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/terminal/zellij/config.kdl";
      "zellij/themes".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/terminal/zellij/themes";
      "zellij/layouts".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/terminal/zellij/layouts";
      "zellij/plugins/zjstatus.wasm".source = pkgs.zellijPlugins.zjstatus;
      "zellij/plugins/zellij-autolock.wasm".source = pkgs.fetchurl {
        url = "https://github.com/fresh2dev/zellij-autolock/releases/download/0.3.0/zellij-autolock.wasm";
        sha256 = "00mbb5ipr2szsknwf2ygf4cs4vg8k0d9s9qb93dfz0arg0dhfzi1";
      };
      "zellij/plugins/zellij-attention.wasm".source = pkgs.fetchurl {
        url = "https://github.com/KiryuuLight/zellij-attention/releases/download/v0.3.1/zellij-attention.wasm";
        sha256 = "0bvjzmh66qbd7ali40awpddr16k9xzrn4cvkxi418wqsnrx362a2";
      };
    };
  };
}
