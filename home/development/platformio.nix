{ pkgs, pkgs-unstable, ... }:

{
  home.packages = with pkgs; [
    platformio
    avrdude
    python3
    python3Packages.virtualenv
  ];

  # VS Code additions
  programs.vscode.profiles.default = {

    # PlatformIO-specific settings
    userSettings = {
      "platformio-ide.useBuiltinPIOCore" = false;
      "platformio-ide.useBuiltinPython" = false;
      "platformio-ide.customPATH" = "/run/wrappers/bin:/home/lauser/.nix-profile/bin:/nix/profile/bin:/home/lauser/.local/state/nix/profile/bin:/etc/profiles/per-user/lauser/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin";
    };

    # C++ and PlatformIO extensions
    extensions = with pkgs-unstable.vscode-extensions; [
      ms-vscode.cpptools # C++ Support
    ]
    # PlatformIO extension from the Marketplace
    ++ pkgs-unstable.vscode-utils.extensionsFromVscodeMarketplace [
      {
        name = "platformio-ide";
        publisher = "platformio";
        version = "3.3.4";
        sha256 = "sha256-qfNz4IYjCmCMFLtAkbGTW5xnsVT8iDnFWjrgkmr2Slk=";
      }
    ];
  };
}
