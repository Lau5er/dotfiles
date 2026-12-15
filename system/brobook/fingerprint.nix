{ config, pkgs, lib, ... }:

{

  # Enable the fingerprint service
  services.fprintd.enable = true;

  # Allow PAM authentication (login, sudo, KDE lock screen)
  security.pam.services.login.fprintAuth = true;
  security.pam.services.sudo.fprintAuth = true;

  # Required on HP EliteBooks: allow redistributable firmware
  hardware.enableRedistributableFirmware = true;

  # mkForce needed to override the Plasma default:
  security.pam.services.kde.fprintAuth = lib.mkForce true;

  # Keep the fingerprint sensor from going to sleep
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="06cb", ATTR{idProduct}=="00f0", ATTR{power/control}="on"
  '';
}
