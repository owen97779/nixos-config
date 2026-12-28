{ config, pkgs, ... }:
let
  ip = "${pkgs.iproute2}/bin/ip";
in
{
  sops.secrets.wireguard-framework.sopsFile = ../../secrets/wireguard.yaml;

  environment.shellAliases = {
    vpn-up = "sudo systemctl start wg-quick-nina-k8s";
    vpn-down = "sudo systemctl stop wg-quick-nina-k8s";
  };

  networking.wg-quick.interfaces.nina-k8s = {
    autostart = false;
    address = [ "10.8.0.2/32" ];
    dns = [ "1.1.1.1" ];
    privateKeyFile = config.sops.secrets.wireguard-framework.path;

    # wg-quick's rules outrank Tailscale's, so look up its table (52) first.
    # Skip Tailscale's own marked packets, or they could loop into the tailnet.
    postUp = ''
      ${ip} -4 rule add not fwmark 0x80000/0xff0000 table 52 priority 5000
      ${ip} -6 rule add not fwmark 0x80000/0xff0000 table 52 priority 5000
    '';
    postDown = ''
      ${ip} -4 rule del priority 5000
      ${ip} -6 rule del priority 5000
    '';

    peers = [
      {
        publicKey = "PY/3B//hAcVmTCnO1T8jcUAvDIkP2V9O7ZN5iWtBCVY=";
        endpoint = "vpn.pachamama.cloud:51829";
        allowedIPs = [
          "0.0.0.0/0"
          "::/0"
        ];
      }
    ];
  };
}
