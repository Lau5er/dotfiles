{ pkgs-unstable, ... }:

{
  programs.vscode.profiles.default.extensions = with pkgs-unstable.vscode-extensions; [
    ms-vscode.cmake-tools
    ms-vscode.makefile-tools
  ];
}
