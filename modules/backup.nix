{
  config,
  lib,
  pkgs,
  ...
}:
let
  btrfs = lib.getExe' pkgs.btrfs-progs "btrfs";
  # Fixed path, so restic can detect unchanged files
  frozen = "/btrfs/snapshots/restic-home";
  dropFrozen = ''
    if [ -d ${frozen} ]; then ${btrfs} subvolume delete ${frozen}; fi
  '';

  secretsFile = ../secrets/framework.yaml;
  haveSecrets = builtins.pathExists secretsFile;

  passwordFile = "/run/secrets/restic-password";
  environmentFile = "/run/secrets/rendered/s3.env";
in
{
  sops = lib.mkIf haveSecrets {
    defaultSopsFile = secretsFile;
    secrets = {
      restic-password = { };
      b2-key-id = { };
      b2-application-key = { };
    };
    templates."s3.env".content = ''
      AWS_ACCESS_KEY_ID=${config.sops.placeholder.b2-key-id}
      AWS_SECRET_ACCESS_KEY=${config.sops.placeholder.b2-application-key}
    '';
  };

  services.btrbk.instances.home = {
    onCalendar = "hourly";
    snapshotOnly = true;
    settings = {
      snapshot_preserve_min = "2d";
      snapshot_preserve = "14d";
      volume."/btrfs" = {
        snapshot_dir = "snapshots";
        subvolume.home = { };
      };
    };
  };

  services.restic.backups.home = {
    # TODO: set the bucket and create secrets/framework.yaml
    repository = "s3:https://s3.eu-central-003.backblazeb2.com/CHANGE-ME-bucket";
    inherit passwordFile environmentFile;
    initialize = true;

    paths = [ frozen ];
    exclude = [
      ".cache"
      "node_modules"
      ".direnv"
      ".venv"
      ".local/share/Trash"
      ".local/share/Steam/steamapps/common"
    ];
    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 5"
      "--keep-monthly 12"
    ];

    backupPrepareCommand = ''
      #!${pkgs.runtimeShell}
      set -e
      ${dropFrozen}
      ${btrfs} subvolume snapshot -r /home ${frozen}
    '';
    backupCleanupCommand = ''
      #!${pkgs.runtimeShell}
      ${dropFrozen}
    '';

    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
    };
  };

  systemd.services.restic-backups-home = {
    unitConfig.ConditionPathExists = [
      passwordFile
      environmentFile
    ];
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "15min";
    };
  };
}
