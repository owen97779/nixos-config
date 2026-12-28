{ lib, pkgs, ... }:
let
  lock = "${lib.getExe pkgs.swaylock} -f";
  opensWith = app: types: lib.genAttrs types (_: "${app}.desktop");
in
{
  xdg.configFile."niri/config.kdl".source = ./niri.kdl;

  gtk = {
    enable = true;
    colorScheme = "dark";
  };

  programs.ghostty = {
    enable = true;
    settings = {
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
    };
  };

  programs.brave = {
    enable = true;
    # Brave can't detect the keyring under niri
    commandLineArgs = [ "--password-store=gnome-libsecret" ];
  };
  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      opensWith "brave-browser" [
        "text/html"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "application/pdf"
      ]
      // opensWith "imv" [
        "image/png"
        "image/jpeg"
        "image/gif"
        "image/webp"
      ]
      // opensWith "mpv" [
        "video/mp4"
        "video/x-matroska"
        "video/webm"
        "video/quicktime"
      ];
  };

  home.packages = [
    pkgs.discord
    pkgs.telegram-desktop
    (pkgs.writeShellApplication {
      name = "snip";
      runtimeInputs = with pkgs; [
        grim
        slurp
        satty
        wl-clipboard
      ];
      text = ''
        area=$(slurp) || exit 0
        mkdir -p "$HOME/Pictures/Screenshots"
        grim -g "$area" - | satty --filename - --copy-command wl-copy \
          --output-filename "$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"
      '';
    })
  ];

  programs.mpv.enable = true;
  programs.imv.enable = true;
  services.swayosd.enable = true;

  services.wlsunset = {
    enable = true;
    sunrise = "07:00";
    sunset = "20:00";
    temperature.night = 4000;
  };

  programs.fuzzel.enable = true;
  services.mako.enable = true;
  services.cliphist.enable = true;
  programs.swaylock = {
    enable = true;
    settings.color = "1e1e2e";
  };

  programs.waybar = {
    enable = true;
    settings.main = {
      layer = "top";
      modules-left = [
        "niri/workspaces"
        "niri/window"
      ];
      modules-center = [ "clock" ];
      modules-right = [
        "tray"
        "network"
        "pulseaudio"
        "battery"
      ];
      clock.format = "{:%a %d %b  %H:%M}";
      battery.format = "bat {capacity}%";
      network = {
        format-wifi = "{essid}";
        format-ethernet = "wired";
        format-disconnected = "offline";
      };
      pulseaudio = {
        format = "vol {volume}%";
        format-muted = "muted";
      };
    };
  };

  services.swayidle = {
    enable = true;
    systemdTargets = [ "niri.service" ];
    timeouts = [
      {
        timeout = 600;
        command = lock;
      }
    ];
    events = {
      before-sleep = lock;
      inherit lock;
    };
  };
  services.polkit-gnome.enable = true;
  systemd.user.services.polkit-gnome.Install.WantedBy = lib.mkForce [ "niri.service" ];
}
