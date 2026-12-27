{ pkgs, ... }:
{
  # Published ports bypass the firewall, so bind to localhost: -p 127.0.0.1:8080:80
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  environment.systemPackages = [ pkgs.containerlab ];
}
