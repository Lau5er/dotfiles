{ config, pkgs, pkgs-unstable, ... }:

{
  imports = [
    ../../home/git.nix
    ../../home/common.nix
    ../../home/nvim.nix
    ../../home/jetbrains-toolbox.nix
  ];

  xdg.configFile."opencode/opencode.json".source = ./opencode.json;

  home.packages = with pkgs; [
    protonup-ng
    keepassxc
    heroic
  ];
}
