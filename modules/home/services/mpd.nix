{
  config,
  pkgs,
  lib,
  username,
  ...
}:
{
  home = {
    packages = [ pkgs.rmpc ];
    file."Music".source = config.lib.file.mkOutOfStoreSymlink "/media/${username}/grind/Music";
    sessionVariables = {
      MPD_HOST = lib.mkForce "${config.home.homeDirectory}/.config/mpd/socket";
      MPD_PORT = lib.mkForce "";
    };
  };

  xdg.configFile."rmpc".source = config.lib.my.dotfile "rmpc";

  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music";
    dataDir = "${config.home.homeDirectory}/.config/mpd";
    extraConfig = ''
      restore_paused "yes"
      bind_to_address "${config.home.homeDirectory}/.config/mpd/socket"
      audio_output {
        type "pipewire"
        name "PipeWire Sound Server"
      }
    '';
  };
  services.mpd-mpris.enable = true;

  systemd.user.services = {
    mpd.Unit.Wants = [ "mpd-mpris.service" ];
    mpd-mpris.Unit.PartOf = [ "mpd.service" ];
  };
  systemd.user.sessionVariables = {
    MPD_HOST = lib.mkForce "${config.home.homeDirectory}/.config/mpd/socket";
    MPD_PORT = lib.mkForce "";
  };
}
