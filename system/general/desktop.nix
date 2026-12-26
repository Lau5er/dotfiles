{ pkgs, ... }:

{
  services = {
    desktopManager.plasma6.enable = true;

    displayManager.sddm = {
      enable = true;
      wayland.enable = true;
    };

    xserver.xkb.layout = "de";

    xserver.enable = true;
  };
  security.pam.services.sddm.enableKwallet = true;

  networking.networkmanager = {
    enable = true;

    plugins = with pkgs; [
      networkmanager-openconnect
    ];
  };

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    konsole
    elisa
    ktnef
  ];

  # Plasma enables these by default; excludePackages can't remove them
  programs.kde-pim.enable = false; # kmail, kontact, merkuro, akonadi
  services.orca.enable = false; # screen reader, force-enables speechd
  services.speechd.enable = false; # text-to-speech, pulls ~0.7 GB of mbrola voices
}
