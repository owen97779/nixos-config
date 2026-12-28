{ pkgs, ... }:
let
  new-project = pkgs.writeShellApplication {
    name = "new-project";
    runtimeInputs = with pkgs; [
      direnv
      git
      uv
    ];
    text = ''
      usage() {
        echo "usage: new-project <zig|python|go|c> <name>" >&2
        exit 1
      }

      [[ $# -eq 2 && -n $2 ]] || usage
      language=$1
      name=$2
      case $language in
        zig | python | go | c) ;;
        *) usage ;;
      esac
      if [[ -e $name ]]; then
        echo "new-project: $name already exists" >&2
        exit 1
      fi

      mkdir -- "$name"
      cd -- "$name"
      git init --quiet
      # Files in the Nix store are read-only
      cp -r --no-preserve=mode ${../templates}/"$language"/. .

      # Flakes only see files git tracks
      git add .
      case $language in
        zig) nix develop -c zig init ;;
        go) nix develop -c go mod init "$name" ;;
        c) nix flake lock ;;
        python) uv init ;;
      esac
      git add .
      direnv allow
    '';
  };
in
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.packages = [
    pkgs.uv
    new-project
  ];
}
