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

      /* GTK3 File Chooser Portal & Dialog Styling (uses Noctalia palette variables) */
      window.dialog.csd headerbar.titlebar {
        background-color: @headerbar_bg_color;
        background-image: none;
        border-bottom: 1px solid alpha(@window_fg_color, 0.08);
        box-shadow: none;
        padding: 4px 10px;
        min-height: 44px;
      }

      window.dialog.csd headerbar.titlebar:backdrop {
        background-color: @headerbar_bg_color;
      }

      window.dialog.csd headerbar.titlebar .title {
        color: @headerbar_fg_color;
        font-weight: 600;
      }

      window.dialog.csd headerbar.titlebar button {
        border-radius: 8px;
        padding: 4px 12px;
        min-height: 28px;
        background-image: none;
        box-shadow: none;
        border: 1px solid alpha(@window_fg_color, 0.10);
        background-color: alpha(@window_fg_color, 0.08);
        color: @window_fg_color;
      }

      window.dialog.csd headerbar.titlebar button:hover {
        background-color: alpha(@window_fg_color, 0.15);
        border-color: alpha(@window_fg_color, 0.18);
      }

      window.dialog.csd headerbar.titlebar button.suggested-action {
        background-color: @accent_bg_color;
        border-color: @accent_bg_color;
        color: @accent_fg_color;
        font-weight: 600;
      }

      window.dialog.csd headerbar.titlebar button.suggested-action label {
        color: @accent_fg_color;
      }

      window.dialog.csd headerbar.titlebar button.suggested-action:hover {
        background-color: shade(@accent_bg_color, 1.06);
        border-color: shade(@accent_bg_color, 1.06);
      }

      window.dialog.csd headerbar.titlebar button.suggested-action:disabled {
        background-color: alpha(@accent_bg_color, 0.35);
        border-color: transparent;
        color: alpha(@accent_fg_color, 0.65);
      }

      filechooser,
      filechooser .view {
        background-color: @window_bg_color;
        color: @window_fg_color;
      }

      filechooser paned > separator {
        min-width: 1px;
        min-height: 1px;
        background-color: alpha(@window_fg_color, 0.08);
        border: none;
      }

      /* Places Sidebar */
      filechooser placessidebar.sidebar,
      filechooser placessidebar.sidebar:backdrop {
        background-color: @sidebar_bg_color;
        color: @sidebar_fg_color;
        border: none;
      }

      filechooser placessidebar list {
        padding: 6px 4px;
      }

      filechooser placessidebar row {
        border-radius: 8px;
        margin: 2px 6px;
        min-height: 34px;
        color: alpha(@sidebar_fg_color, 0.85);
      }

      filechooser placessidebar row:hover:not(:selected) {
        background-color: alpha(@window_fg_color, 0.08);
        color: @window_fg_color;
      }

      filechooser placessidebar row:selected,
      filechooser placessidebar row:selected:hover {
        background-color: @accent_bg_color;
        color: @accent_fg_color;
        font-weight: 600;
      }

      filechooser placessidebar row:selected label,
      filechooser placessidebar row:selected image {
        color: @accent_fg_color;
        opacity: 1.0;
      }

      filechooser placessidebar row:selected:backdrop {
        background-color: alpha(@accent_bg_color, 0.22);
        color: @window_fg_color;
      }

      filechooser placessidebar row:selected:backdrop label,
      filechooser placessidebar row:selected:backdrop image {
        color: @window_fg_color;
      }

      filechooser placessidebar separator {
        background-color: alpha(@window_fg_color, 0.08);
        margin: 6px 12px;
      }

      /* Path Bar Breadcrumbs */
      filechooser #pathbarbox {
        background-color: @window_bg_color;
        border-bottom: 1px solid alpha(@window_fg_color, 0.08);
        padding: 4px 6px;
      }

      filechooser .path-bar.linked > button,
      filechooser .path-bar.linked > button:dir(ltr):first-child,
      filechooser .path-bar.linked > button:dir(ltr):last-child,
      filechooser .path-bar.linked > button:only-child {
        border-style: solid;
        border-width: 1px;
        border-color: alpha(@window_fg_color, 0.10);
        border-radius: 8px;
        -gtk-outline-radius: 8px;
        margin: 2px 3px;
        padding: 3px 10px;
        background-color: alpha(@card_bg_color, 0.85);
        background-image: none;
        box-shadow: none;
        color: alpha(@window_fg_color, 0.82);
      }

      filechooser .path-bar.linked > button:hover:not(:checked) {
        background-color: alpha(@window_fg_color, 0.12);
        border-color: alpha(@window_fg_color, 0.18);
        color: @window_fg_color;
      }

      filechooser .path-bar.linked > button:checked,
      filechooser .path-bar.linked > button:checked:hover {
        background-color: @accent_bg_color;
        border-color: @accent_bg_color;
        color: @accent_fg_color;
        font-weight: 600;
      }

      filechooser .path-bar.linked > button:checked label,
      filechooser .path-bar.linked > button:checked image {
        color: @accent_fg_color;
      }

      /* File List & Headers */
      filechooser treeview.view {
        background-color: @window_bg_color;
        color: @window_fg_color;
        padding: 4px 6px;
      }

      filechooser treeview.view header button {
        background-color: @window_bg_color;
        background-image: none;
        color: alpha(@window_fg_color, 0.58);
        border: none;
        border-bottom: 1px solid alpha(@window_fg_color, 0.08);
        box-shadow: none;
        padding: 6px 10px;
        font-weight: 600;
      }

      filechooser treeview.view header button:hover {
        background-color: alpha(@window_fg_color, 0.06);
        color: @window_fg_color;
      }

      filechooser treeview.view:hover:not(:selected) {
        background-color: alpha(@window_fg_color, 0.06);
      }

      filechooser treeview.view:selected,
      filechooser treeview.view:selected:focus {
        background-color: @accent_bg_color;
        color: @accent_fg_color;
      }

      filechooser treeview.view:selected:backdrop {
        background-color: alpha(@accent_bg_color, 0.22);
        color: @window_fg_color;
      }

      /* Footer / Extra Options Bar */
      filechooser .dialog-action-box,
      filechooser actionbar > revealer > box {
        background-color: @sidebar_bg_color;
        border-top: 1px solid alpha(@window_fg_color, 0.08);
        padding: 8px 14px;
      }

      filechooser entry {
        border-radius: 8px;
        padding: 4px 10px;
        background-color: @card_bg_color;
        border: 1px solid alpha(@window_fg_color, 0.12);
        box-shadow: none;
      }

      filechooser entry:focus {
        border-color: @accent_bg_color;
      }

      filechooser scrollbar {
        background-color: transparent;
        border: none;
      }

      filechooser scrollbar slider {
        border-radius: 6px;
        min-width: 5px;
        min-height: 5px;
        background-color: alpha(@window_fg_color, 0.22);
        border: none;
      }

      filechooser scrollbar slider:hover {
        background-color: alpha(@window_fg_color, 0.45);
      }

      filechooser scrollbar slider:active {
        background-color: @accent_bg_color;
      }
    '';
    gtk4.extraConfig = {
      gtk-recent-files-enabled = false;
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface".color-scheme = "prefer-dark";
    "org/gnome/desktop/privacy".remember-recent-files = false;
    "org/gtk/settings/file-chooser" = {
      location-mode = "path-bar";
      show-hidden = false;
      show-size-column = true;
      show-type-column = false;
      sidebar-width = 185;
      sort-column = "name";
      sort-directories-first = true;
      sort-order = "ascending";
      startup-mode = "cwd";
      window-size = lib.hm.gvariant.mkTuple [
        920
        620
      ];
    };
  };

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
      standard_dialogs=xdgdesktopportal
      style=kvantum
    '';
    "qt5ct/qt5ct.conf".text = ''
      [Appearance]
      icon_theme=Papirus-Dark
      standard_dialogs=xdgdesktopportal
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
