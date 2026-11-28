{ lib, pkgs, ... }:
{
  options.my = {
    hardware = {
      asus.enable = lib.mkEnableOption "ASUS laptop hardware quirks and Aura/profile controls";
      nvidia.enable = lib.mkEnableOption "NVIDIA GPU support";
      intel.enable = lib.mkEnableOption "Intel VA-API graphics drivers";
    };

    shell.startDir = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional default working directory for bare `cd` in Fish.";
    };

    terminal = {
      command = lib.mkOption {
        type = lib.types.str;
        default = "wezterm";
        description = "Default terminal executable name.";
      };
      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.wezterm;
        description = "Default terminal package.";
      };
      desktopId = lib.mkOption {
        type = lib.types.str;
        default = "org.wezfurlong.wezterm.desktop";
        description = "Desktop entry ID for xdg-terminal-exec.";
      };
      icon = lib.mkOption {
        type = lib.types.str;
        default = "org.wezfurlong.wezterm";
        description = "Icon name for the default terminal.";
      };
      appId = lib.mkOption {
        type = lib.types.str;
        default = "org.wezfurlong.wezterm";
        description = "Wayland app_id of the default terminal.";
      };
    };
  };
}
