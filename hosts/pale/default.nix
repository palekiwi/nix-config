{ pkgs, ... }:

{
  imports = [
    ../../modules/cachix.nix
    ../../modules/docker.nix
    ../../modules/fonts.nix
    ../../modules/ibus.nix
    ../../modules/nix-ld.nix
    ../../modules/sops.nix
    ../../modules/yubikey.nix
    ../../users/pl/default.nix
    ./acuity.nix
    ./awesome.nix
    ./bluetooth.nix
    ./firewall-docker.nix
    ./hardware-configuration.nix
    ./locale.nix
    ./local-tts.nix
    ./notifications-server.nix
    ./nvidia.nix
    ./opentabletdriver.nix
    ./packages.nix
    ./picom.nix
    ./sc-controller-cc
    ./sound.nix
    ./ssh.nix
    ./steam-ssd.nix
    ./system.nix
    ./user.nix
  ];

  config = {
    modules.docker.enable = true;
    modules.ibus.enable = true;
    hardware.nvidia-container-toolkit.enable = true;

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.kernelPackages = pkgs.linuxPackages_latest;
    boot.extraModprobeConfig = ''
      options cfg80211 ieee80211_regdom=TW
    '';
    hardware.wirelessRegulatoryDatabase = true;

    boot.initrd.luks.devices = {
      "luks-f9d8ffcf-b76f-4a3e-acad-90a6665d1bfc" = {
        device = "/dev/disk/by-uuid/f9d8ffcf-b76f-4a3e-acad-90a6665d1bfc";
      };
    };

    networking.hostName = "pale";

    networking.networkmanager.enable = true;

    system.stateVersion = "24.11";
  };
}
