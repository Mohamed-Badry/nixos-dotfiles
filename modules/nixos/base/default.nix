{
  hostname,
  inputs,
  pkgs,
  ...
}:
{
  networking = {
    hostName = hostname;
    networkmanager.enable = true;
  };

  time.timeZone = "Africa/Cairo";
  i18n.defaultLocale = "en_US.UTF-8";

  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };

  nixpkgs.config.allowUnfree = true;
  nix = {
    buildLogRetention = "30d";
    registry = {
      nixpkgs.flake = inputs.nixpkgs;
      dotfiles.flake = inputs.self;
    };
    settings = {
      keep-outputs = true;
      keep-derivations = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      trusted-users = [
        "root"
        "@wheel"
      ];
      extra-substituters = [
        "https://noctalia.cachix.org"
        "https://cache.numtide.com"
      ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
  };

  xdg.directories = {
    enable = true;
    cache-home = "$HOME/.cache";
    config-home = "$HOME/.config";
    data-home = "$HOME/.local/share";
    state-home = "$HOME/.local/state";
  };

  system = {
    stateVersion = "26.05";
    extraDependencies =
      let
        shells = inputs.self.devShells.${pkgs.stdenv.hostPlatform.system};
      in
      [
        shells.default.inputDerivation
        shells.rust.inputDerivation
        shells.python.inputDerivation
        shells.typst.inputDerivation
      ];
  };

  systemd.settings.Manager = {
    DefaultTimeoutStopSec = 10;
  };

  systemd.user.settings.Manager = {
    DefaultTimeoutStopSec = 10;
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };
}
