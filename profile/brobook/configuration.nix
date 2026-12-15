{ config, lib, pkgs, pkgs-unstable, ... }:
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ../../system/common/base.nix
      ../../system/general/iscsi.nix
      ../../system/brobook/fingerprint.nix
      ../../system/brobook/wifi.nix
      ../../system/brobook/usb-dock.nix

    #  ../../system/development/stm32.nix
    ];

  # For BIOS updates
  services.fwupd.enable = true;
  boot.kernelModules = [ "sg" ];

  boot.initrd.luks.devices."luks-2e946b90-1c34-4930-a20c-0d7cd0bc654e".device = "/dev/disk/by-uuid/2e946b90-1c34-4930-a20c-0d7cd0bc654e";
  networking.hostName = "brobook"; # Define your hostname.

  networking.firewall.allowedTCPPorts = [ 3923 5114 ];

  hardware.graphics.enable = true;
  hardware.enableRedistributableFirmware = true;
#  hardware.firmware = [
#    (pkgs.runCommand "fix-yellow-carp-dmcub" {} ''
#      mkdir -p $out/lib/firmware/amdgpu
#      cp ${pkgs.fetchurl {
#        url = "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/20260810/amdgpu/yellow_carp_dmcub.bin";
#        hash = "sha256-S8uR1YunJ2hIRbAqnN0y83y1qfcb1Lk9TmeAlEZc2kc=";
#      }} $out/lib/firmware/amdgpu/yellow_carp_dmcub.bin
#    '')
#    pkgs.linux-firmware
#  ];

  services.ollama-custom = {
    enable = false;
    backend = "rocm";
    contextLength = 65536;
    numParallel = 1;
  };

  users.users.lauser = {
    extraGroups = [ "networkmanager" "docker" "dialout" "plugdev" "video" ]; # Enable 'sudo' for the user.
  };

  programs.firefox = {
    package = pkgs.firefox;
  };
  programs.ausweisapp = {
    enable = true;
    openFirewall = true;
  };

  programs.twindesk = {
    enable = true;
    openFirewall = true;
    user = "lauser";
  };

  # Run foreign binaries (JetBrains Toolbox, Android Studio, emulator) with the libs they need
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # Base GUI/X11
      libx11
      libxcb
      libxext
      libxcomposite
      libxdamage
      libxfixes
      libxrandr
      libxrender
      libxtst
      libxkbcommon
      libxv
      libxau
      libxcvt
      libxi
      libxt
      libxcursor
      libice
      libsm
      # XCB helpers
      libxcb-util
      libxcb-cursor
      libxcb-image
      libxcb-keysyms
      libxcb-render-util
      libxshmfence
      libxkbfile
      # Graphics
      libGL
      libGLU
      libdrm
      mesa
      libgbm
      # Fonts & images
      fontconfig
      freetype
      libpng
      libjpeg
      libwebp
      # Audio
      pulseaudio
      alsa-lib
      # Misc (Qt WebEngine/emulator)
      nss
      nspr
      expat
      libbsd
      wayland
      udev
    ];
  };

  environment.systemPackages = with pkgs; [
    direnv
    pika-backup
    kdePackages.partitionmanager
    #brave
    ntfs3g
    keepassxc
    kdePackages.kwallet
    libsecret
    pkgs-unstable.github-copilot-cli
    pkgs-unstable.winboat
    bash #fix for copilot
    pkgs-unstable.opencode
    iw
    aider-chat
    copyparty
    android-tools
    brightnessctl
    aider-chat
    (pkgs-unstable.darktable.override {
    withAi = true;
    onnxruntime = pkgs-unstable.onnxruntime.override { rocmSupport = false; };
  })
  ];

  environment.sessionVariables = {
  XDG_CURRENT_DESKTOP = "KDE";
  KDE_SESSION_VERSION = "6";
  };

  nixpkgs.config.packageOverrides = pkgs: {
  keepassxc = pkgs.keepassxc.overrideAttrs (oldAttrs: {
    postInstall = (oldAttrs.postInstall or "") + ''
      wrapProgram $out/bin/keepassxc \
        --set XDG_CURRENT_DESKTOP KDE \
        --set KDE_FULL_SESSION true
    '';
  });
  };

  security.pam.services.login.enableKwallet = true;
  security.pam.services.kde.enableKwallet = true;

  environment.variables = {
    LANG = "de_DE.UTF-8";
  };

   environment.etc."xdg/openvfs/config.json".source = "${pkgs.openvfs}/etc/xdg/openvfs/config.json";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Configure console keymap
  console.keyMap = "de";

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Limit build parallelism to ~28 GB RAM (7 cores * 4 GB per core)
  nix.settings.cores = 7;

  nixpkgs.config.permittedInsecurePackages = [ "pnpm-10.29.2" "electron-40.10.5" ];

  # Temporary site block: true = YouTube + Instagram blocked
  networking.extraHosts = lib.mkIf false ''
    127.0.0.1 youtube.com www.youtube.com m.youtube.com
    127.0.0.1 instagram.com www.instagram.com
  '';

  system.stateVersion = "25.11"; # Did you read the comment?

}
