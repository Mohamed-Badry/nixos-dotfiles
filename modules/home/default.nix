{ config, username, ... }:
{
  imports = [
    ./desktop/niri.nix
    ./desktop/noctalia.nix
    ./programs/vcs.nix
    ./programs/shell.nix
    ./programs/terminal.nix
    ./programs/agents.nix
    ./programs/apps.nix
    ./programs/thunar.nix
    ./programs/media.nix
    ./services/espanso.nix
    ./services/mpd.nix
    ./theme/default.nix
    ./xdg
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.05";
    sessionVariables = {
      EDITOR = "hx";
      VISUAL = "hx";
      SUDO_EDITOR = "hx";
    };
  };

  lib.my.dotfile =
    relPath:
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/${relPath}";

  programs.home-manager.enable = true;
}
