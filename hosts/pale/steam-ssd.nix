{ ... }:
{
  fileSystems."/mnt/steam" = {
    device = "/dev/disk/by-label/steam";
    fsType = "ext4";
    options = [
      "nofail"
      "noatime"
      "x-systemd.automount"
      "x-systemd.device-timeout=5s"
    ];
  };
}
