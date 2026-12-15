{ pkgs, ... }:
let
  panelConfig = {
    location = "bottom";
    widgets = [
      "org.kde.plasma.kickoff"
      "org.kde.plasma.pager"
      {
        iconTasks = {
          launchers = [
            "applications:org.kde.dolphin.desktop"
            "applications:firefox.desktop"
            "applications:org.keepassxc.KeePassXC.desktop"
            "applications:spotify.desktop"
            "applications:org.kde.plasma-systemmonitor.desktop"
            "applications:systemsettings.desktop"
            "applications:thunderbird.desktop"
          ];
          settings = {
            General = {
              sortingStrategy = 1;
            };
          };
        };
      }
      "org.kde.plasma.marginsseparator"
      "org.kde.plasma.systemtray"
      "org.kde.plasma.digitalclock"
      "org.kde.plasma.showdesktop"
    ];
  };
in
{
  programs.plasma = {
    enable = true;
    session.sessionRestore.excludeApplications = [ "code" "code-oss" "com.visualstudio.code" ];
    workspace = {
      clickItemTo = "select";
      lookAndFeel = "org.kde.breezedark.desktop";
    };

    # Regional settings: English UI, German formats.
    # Only use locales that exist in glibc (see i18n.supportedLocales);
    # Plasma's own picks like en_DE / en_150 make perl & co. print locale warnings.
    configFile."plasma-localerc".Formats = {
      LANG = "en_US.UTF-8";
      LC_ADDRESS = "de_DE.UTF-8";
      LC_MEASUREMENT = "de_DE.UTF-8";
      LC_MONETARY = "de_DE.UTF-8";
      LC_PAPER = "de_DE.UTF-8";
      LC_TIME = "de_DE.UTF-8";
    };

    panels = [
      (panelConfig // { screen = 0; })
      (panelConfig // { screen = 1; })
      (panelConfig // { screen = 2; })
    ];
  };
}
