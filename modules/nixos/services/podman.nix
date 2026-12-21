{ config, pkgs, ... }:
{
  virtualisation.podman = {
    enable = true;
    # Creates an alias/symlink so 'docker' commands invoke podman
    dockerCompat = true;
    # Enable container name resolution on the default network
    defaultNetwork.settings.dns_enabled = true;

  };
  virtualisation.containers = {
    enable = true;
    registries.settings = {
      unqualified-search-registries = [ "docker.io" ];
    };
  };

  environment.systemPackages = with pkgs; [
    podman-compose
  ];

  hardware.nvidia-container-toolkit.enable = config.my.hardware.nvidia.enable;
}
