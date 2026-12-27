{ pkgs, username, ... }:
{
  programs.niri = {
    enable = true;
    useNautilus = false;
  };
  services.displayManager = {
    defaultSession = "niri";
    sddm = {
      enable = true;
      wayland.enable = true;
    };
  };
  security.pam.services.swaylock = { };

  services.xserver.xkb.layout = "gb";

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;
  hardware.bluetooth.enable = true;

  services.upower = {
    enable = true;
    criticalPowerAction = "PowerOff";
  };

  services.udev.packages = [ pkgs.swayosd ];

  networking.networkmanager.enable = true;
  users.users.${username}.extraGroups = [
    "networkmanager"
    "video"
  ];

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
  ];

  programs.chromium = {
    enable = true;
    extensions = [ "nngceckbapebfimnlniiiahkandclblb" ];
    extraOpts = {
      BraveRewardsDisabled = true;
      BraveWalletDisabled = true;
    };
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.systemPackages = with pkgs; [
    wl-clipboard
    brightnessctl
    playerctl
    xwayland-satellite
  ];
}
