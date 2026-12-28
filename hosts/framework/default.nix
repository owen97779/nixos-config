{ inputs, username, ... }:
{
  imports = [
    inputs.nixos-hardware.nixosModules.framework-amd-ai-300-series
    ./disk.nix
    ./wireguard.nix
    ../../modules/autologin.nix
    ../../modules/desktop.nix
    ../../modules/backup.nix
    ../../modules/containers.nix
    ../../modules/dev.nix
    ../../modules/gaming.nix
    ../../modules/networking.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "usb_storage"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-amd" ];
  hardware.enableRedistributableFirmware = true;

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 15;
    editor = false;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  services.automatic-timezoned.enable = true;

  home-manager.users.${username} = {
    imports = [
      ../../home
      ../../home/desktop.nix
    ];
    home.stateVersion = "26.11";
  };

  system.stateVersion = "26.11";
}
