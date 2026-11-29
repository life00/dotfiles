{ ... }:
{
  # btrfs scrubbing and maintenance
  services.btrfs.autoScrub = {
    enable = true;
    fileSystems = [
      "/"
      "/home"
      "/var/swap"
      "/snsh"
      "/opt/user"
    ];
  };

  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  boot.tmp.useTmpfs = true;

  systemd.tmpfiles.rules = [
    # snsh directory structure for awecron snapshots
    "d /snsh/automatic/home/1d 0755 root root -"
    "d /snsh/automatic/home/1h 0755 root root -"
    # kernel configuration
    # return emptied data chunks to unallocated so btrfs metadata can always grow
    "w /sys/fs/btrfs/*/allocation/data/dynamic_reclaim - - - - 1"
    "w /sys/fs/btrfs/*/allocation/data/periodic_reclaim - - - - 1"
  ];
}
