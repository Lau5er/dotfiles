{ pkgs, pkgs-unstable, vscode-extensions, ... }:

{
  programs.vscode = {
    enable = true;
    package = pkgs-unstable.vscode;
    mutableExtensionsDir = false;

    profiles.default = {

      # General settings (appearance, privacy)
      userSettings = {
        "telemetry.telemetryLevel" = "off";
        "update.mode" = "none";
        "window.restoreWindows" = "none";
        "workbench.startupEditor" = "newUntitledFile";
        "editor.fontSize" = 14;
      };

      # General extensions
      extensions = with pkgs-unstable.vscode-extensions; [
        bbenoist.nix # Nix syntax highlighting
        mkhl.direnv # direnv integration

        github.copilot-chat
        yzane.markdown-pdf # Markdown PDF Export
      ];
    };
  };
}
