{ ... }:

{
  # Num Lock on everywhere: SDDM login screen and the Plasma session.
  services.displayManager.sddm = {
    enable = true;
    settings.General.Numlock = "on";
  };

  # System-wide Plasma default ("NumLock on Plasma startup: Turn on", 0 = on);
  # a user's own ~/.config/kcminputrc still wins.
  environment.etc."xdg/kcminputrc".text = ''
    [Keyboard]
    NumLock=0
  '';
}
