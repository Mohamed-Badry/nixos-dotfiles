{
  pkgs,
  lib,
  ...
}:
{
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "kvantum";
  };

  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    gtk3.extraConfig = {
      gtk-recent-files-enabled = false;
      gtk-recent-files-max-age = 0;
    };
    gtk3.extraCss = ''
      @import url("noctalia.css");
    '';
    gtk4.extraConfig = {
      gtk-recent-files-enabled = false;
    };
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  home = {
    packages = [
      pkgs.qt6.qtsvg
      pkgs.qt6.qtimageformats
      pkgs.qt6Packages.qt6ct
      pkgs.libsForQt5.qt5ct
      pkgs.kdePackages.breeze
      pkgs.rose-pine-kvantum
      pkgs.kdePackages.qtstyleplugin-kvantum
      pkgs.libsForQt5.qtstyleplugin-kvantum
    ];

    pointerCursor = {
      enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
      gtk.enable = true;
      x11.enable = true;
    };

    sessionVariables = {
      QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";
    };
  };

  xdg.configFile = {
    "kdeglobals".text = ''
      [General]
      ColorScheme=rose-pine-iris

      [Colors:View]
      BackgroundAlternate=25,23,36
      BackgroundNormal=25,23,36
      ForegroundNormal=224,222,244

      [Colors:Window]
      BackgroundNormal=31,29,46
      ForegroundNormal=224,222,244
    '';
    "qt6ct/qt6ct.conf".text = ''
      [Appearance]
      icon_theme=Papirus-Dark
      style=kvantum
    '';
    "qt5ct/qt5ct.conf".text = ''
      [Appearance]
      icon_theme=Papirus-Dark
      style=kvantum
    '';
    "Kvantum/kvantum.kvconfig".text = ''
      [General]
      theme=rose-pine-iris
    '';
    "Kvantum/rose-pine-iris/rose-pine-iris.svg".source =
      "${pkgs.rose-pine-kvantum}/share/Kvantum/themes/rose-pine-iris/rose-pine-iris.svg";
    "Kvantum/rose-pine-iris/rose-pine-iris.kvconfig".source =
      pkgs.runCommand "rose-pine-iris.kvconfig" { }
        ''
          substitute \
            ${pkgs.rose-pine-kvantum}/share/Kvantum/themes/rose-pine-iris/rose-pine-iris.kvconfig \
            "$out" \
            --replace-fail 'translucent_windows=false' 'translucent_windows=true' \
            --replace-fail 'blurring=false' 'blurring=true' \
            --replace-fail 'transparent_dolphin_view=false' 'transparent_dolphin_view=true' \
            --replace-fail 'respect_DE=true' 'respect_DE=false'
        '';
  };
}
