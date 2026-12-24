{
  config,
  lib,
  pkgs,
  username,
  ...
}:
{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = lib.optionals config.my.hardware.intel.enable [
      pkgs.intel-media-driver
      pkgs.intel-vaapi-driver
    ];
    extraPackages32 = lib.optionals config.my.hardware.intel.enable [
      pkgs.pkgsi686Linux.intel-media-driver
      pkgs.pkgsi686Linux.intel-vaapi-driver
    ];
  };

  services = {
    # Enable udisks2 and gvfs so file managers can auto-detect and mount disks
    gvfs.enable = true;
    udisks2.enable = true;
    tumbler.enable = true;
  };

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };

  # GUI backend required by thunar-archive-plugin (ships org.gnome.FileRoller.tap)
  environment.systemPackages = [ pkgs.file-roller ];

  # Home Manager boot activation runs dconfSettings without XDG_RUNTIME_DIR,
  # causing gvfsd-fuse to fall back to ~/.gvfs and crash on bus teardown,
  # leaving a stale FUSE mount that blocks Thunar from opening $HOME.
  systemd = {
    services."home-manager-${username}".environment = {
      GIO_USE_VFS = "local";
      GVFS_DISABLE_FUSE = "1";
    };

    user.services = {
      xdg-desktop-portal-gnome.wantedBy = [ "graphical-session.target" ];
      xdg-desktop-portal-gtk.wantedBy = [ "graphical-session.target" ];
    };
  };

  programs.niri.enable = true;

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    QT_QPA_PLATFORM = "wayland";
    SDL_VIDEODRIVER = "wayland";
    HANDY_GDK_BACKEND = "wayland";
  };

  fonts = {
    packages = [
      pkgs.nerd-fonts.jetbrains-mono
      pkgs.nerd-fonts.fira-code
      pkgs."kawkab-mono-font"
    ];
    fontconfig.defaultFonts.monospace = [
      "JetBrainsMono Nerd Font"
      "DejaVu Sans Mono"
      "Kawkab Mono"
    ];
  };

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = [
          "gnome"
          "gtk"
        ];
      };
      niri = {
        default = [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gnome" ];
      };
    };
  };
}
