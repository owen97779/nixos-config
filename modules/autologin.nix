{
  config,
  pkgs,
  username,
  ...
}:
{
  # Only safe because the disk is encrypted
  services.displayManager.autoLogin = {
    enable = true;
    user = username;
  };

  # Unlock the keyring with the disk passphrase. Must run before the "permit" rule (10300)
  systemd.services.display-manager.serviceConfig.KeyringMode = "inherit";
  security.pam.services.sddm-autologin.rules.auth = {
    systemd_loadkey = {
      order = 10210;
      control = "optional";
      modulePath = "${config.systemd.package}/lib/security/pam_systemd_loadkey.so";
    };
    gnome_keyring = {
      order = 10220;
      control = "optional";
      modulePath = "${pkgs.gnome-keyring}/lib/security/pam_gnome_keyring.so";
    };
  };
}
