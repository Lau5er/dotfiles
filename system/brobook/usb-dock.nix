{ ... }:

{
  # ThinkPad USB-C Dock Gen2 (40AS) on the HP EliteBook 665 G11
  #
  # Problem: the dock sporadically disconnects (all dock hubs at once,
  # "USB disconnect") and stops charging afterwards. Right after, the log shows:
  #   xhci_hcd 0000:e5:00.3: Refused to change power state from D0 to D3hot
  # The dock hubs had runtime PM set to "auto" and were allowed to autosuspend.
  #
  # Fix: disable runtime PM for the dock hubs and the AMD xHCI controller
  # they hang off, so neither the hubs nor the controller go to sleep.
  services.udev.extraRules = ''
    # Lenovo Dock Gen2 hubs (USB2: a392/a394/a395, USB3: a391/a393) + Ethernet (a387)
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="17ef", ATTR{idProduct}=="a38[7]|a39[1-5]", TEST=="power/control", ATTR{power/control}="on"

    # AMD xHCI controller (1022:15d6) the dock is attached to
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x1022", ATTR{device}=="0x15d6", ATTR{power/control}="on"
  '';
}
