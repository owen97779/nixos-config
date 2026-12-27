{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    viAlias = true;
    withRuby = false;
    withPython3 = false;
    plugins = with pkgs.vimPlugins; [
      which-key-nvim
      telescope-nvim
      plenary-nvim
      neo-tree-nvim
      nui-nvim
      nvim-web-devicons
      nvim-lspconfig
      gitsigns-nvim
      nvim-treesitter.withAllGrammars
    ];
    extraPackages = with pkgs; [
      nixd
      basedpyright
      bash-language-server
      yaml-language-server
    ];
    initLua = builtins.readFile ./init.lua;
  };
}
