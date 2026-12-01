{ pkgs, username, ... }:
{
  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.brush;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "input"
    ];
  };
}
