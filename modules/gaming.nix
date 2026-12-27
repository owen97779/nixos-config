{ pkgs, username, ... }:
{
  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  # Subvolume, so /home snapshots and restic skip it
  systemd.tmpfiles.rules = [ "v /home/${username}/Games 0755 ${username} users -" ];
}
