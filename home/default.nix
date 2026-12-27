{
  config,
  inputs,
  pkgs,
  username,
  ...
}:
let
  rebuild-pmcubuntu = pkgs.writeShellApplication {
    name = "rebuild-pmcubuntu";
    text = ''
      config=$(nix build --no-link --print-out-paths ${config.programs.nh.flake}#homeConfigurations.pmcubuntu.activationPackage)
      nix copy --substitute-on-destination --to "ssh://pmcubuntu?remote-program=.nix-profile/bin/nix-store" "$config"
      # shellcheck disable=SC2029
      ssh pmcubuntu "PATH=\$HOME/.nix-profile/bin:\$PATH $config/activate"
    '';
  };
in
{
  imports = [
    ./neovim.nix
    ./tmux.nix
    inputs.nix-index-database.homeModules.nix-index
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      rebuild = "nh os switch --ask";
      try = "nh os test --ask";
      lg = "lazygit";
      pmcubuntu = "ssh -t pmcubuntu .nix-profile/bin/repo";
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "Mohammad Shikha";
      user.email = "speedway45@live.co.uk";
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  programs.starship.enable = true;
  programs.fzf = {
    enable = true;
    historyWidget.command = "";
  };
  programs.atuin = {
    enable = true;
    flags = [ "--disable-up-arrow" ];
    settings.update_check = false;
  };
  programs.nh = {
    enable = true;
    flake = "${config.home.homeDirectory}/nixos-config";
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*".SetEnv.TERM = "xterm-256color"; # servers lack Ghostty's terminfo
  };

  programs.nix-index-database.comma.enable = true;
  programs.tealdeer.enable = true;
  programs.bat.enable = true;
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
  programs.zoxide.enable = true;
  programs.lazygit.enable = true;
  programs.rbw.enable = true;
  programs.yazi.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.packages = with pkgs; [
    pinentry-curses
    ripgrep
    fd
    jq
    yq-go
    btop
    tree
    unzip
    gh
    bluetui
    rebuild-pmcubuntu
  ];
}
