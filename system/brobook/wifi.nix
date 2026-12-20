{ config, pkgs, ... }:
{
  boot.extraModprobeConfig = ''
    options cfg80211 ieee80211_regdom="DE"
    options mt7921e disable_aspm=y
    options rtw89_pci disable_aspm=y
  '';

  networking.networkmanager.wifi.scanRandMacAddress = true;
  hardware.wirelessRegulatoryDatabase = true;
  networking.networkmanager.wifi.powersave = false;
}
