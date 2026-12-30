{ username, ... }:
{
  fileSystems = {
    "/" = {
      options = [
        "compress=zstd"
        "noatime"
      ];
    };

    "/media/${username}/grind" = {
      device = "/dev/disk/by-uuid/a44ac444-0fa7-404a-a655-9cc05676fa1e";
      fsType = "btrfs";
      options = [
        "subvol=@grind"
        "compress=zstd"
        "noatime"
      ];
    };

    "/media/${username}/productivity" = {
      device = "/dev/disk/by-uuid/a44ac444-0fa7-404a-a655-9cc05676fa1e";
      fsType = "btrfs";
      options = [
        "subvol=@productivity"
        "compress=zstd"
        "noatime"
      ];
    };
  };
}
