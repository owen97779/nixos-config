{
  lib,
  pkgs,
  username,
  ...
}:
let
  repo = pkgs.writeShellApplication {
    name = "repo";
    runtimeInputs = with pkgs; [
      fzf
      tmux
    ];
    text = builtins.readFile ./repo.sh;
  };
in
{
  imports = [
    ../../home/neovim.nix
    ../../home/projects.nix
    ../../home/tmux.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.11";
    packages = [
      pkgs.fzf
      pkgs.ripgrep
      repo
    ];
  };

  nix = {
    package = pkgs.nix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  programs.man.enable = false;
  xdg.mime.enable = false;

  programs.neovim.extraPackages = [ pkgs.gopls ];

  programs.tmux = {
    focusEvents = true; # lets Neovim notice files Claude has edited
    extraConfig = "bind f display-popup -E ${lib.getExe repo}";
  };
}
