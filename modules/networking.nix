{
  config,
  pkgs,
  username,
  ...
}:
{
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
    extraSetFlags = [ "--accept-routes" ];
  };

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  programs.trippy.enable = true;

  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ username ];
    };
  };

  users.users.${username}.extraGroups = [ "wireshark" ];

  networking.firewall = {
    enable = true;
    interfaces.${config.services.tailscale.interfaceName}.allowedTCPPorts = [ 22 ];
  };

  environment.systemPackages = with pkgs; [
    wireguard-tools
    nmap
    netcat-openbsd
    socat
    iperf3
    mtr
    traceroute
    tcpdump
    dnsutils
    whois
    arp-scan
    ipcalc
    openssl
    ethtool
  ];
}
