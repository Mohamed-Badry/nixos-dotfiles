{ config, ... }:
{
  xdg.configFile."espanso".source = config.lib.my.dotfile "espanso";
}
