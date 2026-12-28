# nixos-config

NixOS and Home Manager config for all my machines.

- `hosts/`: one folder per machine
- `modules/`: system features a host can import
- `home/`: user config

## Commands

Defined in `home/default.nix`:

```sh
try                 # apply until reboot
rebuild             # apply permanently
rebuild-pmcubuntu   # apply to pmcubuntu
pmcubuntu           # open a repo on pmcubuntu
```

Defined in `hosts/framework/wireguard.nix`:

```sh
vpn-up              # connect to the VPN
vpn-down            # disconnect
```

Standard:

```sh
nh os rollback      # undo
nix flake update    # update inputs, then rebuild
nix fmt             # format
```

`git add` new files, or Nix won't see them.
