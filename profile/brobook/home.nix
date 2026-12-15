{ config, pkgs, pkgs-unstable, plasma-manager, ... }:

let
  kp-unlock-script = pkgs.writeShellScriptBin "kp-unlock" ''
    ${pkgs.libsecret}/bin/secret-tool lookup database keepass | ${pkgs.keepassxc}/bin/keepassxc --pw-stdin "$HOME/Nextcloud/Keepass/Linus-21.kdbx"
  '';
in

{
  imports = [
    ../../home/common.nix
    ../../home/nvim.nix
    ../../home/jetbrains-toolbox.nix
    ../../home/git.nix
    ../../home/office/libreOffice.nix
    ../../home/3d/orca.nix

    ../../home/development/vscode.nix
    ../../home/development/vscode-esp32.nix
    ../../home/office/latex.nix
    ../../home/development/platformio.nix
    plasma-manager.homeModules.plasma-manager
    ./plasma.nix
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  systemd.user.services.aiderdesk-web = {
    Unit.Description = "AiderDesk browser UI";
    Service = {
      ExecStart = "${pkgs.nodejs_24}/bin/npm exec --yes --package=@aiderdesk/aiderdesk@0.86.0 -- aiderdesk start";
      Restart = "on-failure";
      RestartSec = "5s";
      WorkingDirectory = "%h";
    };
    Install.WantedBy = [ "default.target" ];
  };

  home.packages = with pkgs; [
    clang-tools
    teams-for-linux
    pkgs-unstable.makemkv
    pkgs.freecad
    openscad

    kp-unlock-script
  ];

  xdg.desktopEntries.keepass-fingerprint = {
    name = "KeePass Fingerprint";
    genericName = "Passwort-Manager";
    # Use the script's path in the Nix store
    exec = "${kp-unlock-script}/bin/kp-unlock";
    icon = "keepassxc";
    terminal = false;
    categories = [ "Utility" ];
  };

  xsession.numlock.enable = true;
}
