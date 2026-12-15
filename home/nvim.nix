{ config, pkgs, ... }:

# Neovim: the config lives as a git submodule in ~/dotfiles/config/nvim
# and is linked out-of-store so edits take effect without a rebuild.
{
  home.packages = with pkgs; [
    neovim
    ripgrep
    nixd # Nix LSP (expected by config/nvim/plugin/lsp.lua)
  ];

  xdg.configFile.nvim.source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/nvim";
}
