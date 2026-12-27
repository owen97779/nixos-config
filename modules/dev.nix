{ pkgs, ... }:
{
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    unstable.claude-code
    unstable.codex
    gnmic
    kubectl
    k9s
    kubernetes-helm
    restic
    uv
    gnumake
  ];
}
