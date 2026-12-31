{ pkgs, lib, ... }:

{
  home.username = "lauser";
  home.homeDirectory = "/home/lauser";
  home.stateVersion = "25.05";

  programs.bash = {
    enable = true;
    initExtra = ''
      emu() {
        DRI_DRIVER_PATH="$(dirname "$(readlink -f "$NIX_LD_LIBRARY_PATH/libEGL_mesa.so.0")")/dri"
        LD_LIBRARY_PATH="$(ls -d /nix/store/mesa-libgbm-*/lib 2>/dev/null | sort -V | tail -n1):$LD_LIBRARY_PATH"
        export DRI_DRIVER_PATH LD_LIBRARY_PATH QT_QPA_PLATFORM=xcb
        exec ~/Android/Sdk/emulator/emulator -avd Pixel_10_Pro_XL
      }
    '';
    shellAliases = {
      btw = "echo i use nixos, btw";
      # Rebuild the current host via nh (flake from NH_FLAKE, host auto-detected, asks for sudo itself, shows package diff)
      reb = "nh os switch --show-trace";
      # GitHub token for the Claude Code GitHub plugin, only for claude (not every shell process)
      claude = "GITHUB_PERSONAL_ACCESS_TOKEN=$(gh auth token 2>/dev/null) claude";
      # Authenticated flake update, avoids GitHub's 60 requests/h anonymous rate limit
      nfu = ''NIX_CONFIG="access-tokens = github.com=$(gh auth token)" nix flake update'';
    };
  };

  programs.gh.enable = true;

  home.packages = with pkgs; [
    nil
    nixpkgs-fmt
    nodejs
    claude-code
    gcc
    # Discord 1.0.171 dropped the legacy module updater: with no updater it only
    # loads modules from build_info.json's localModulesRoot, which nixpkgs doesn't
    # set yet ("Cannot find module 'discord_desktop_core'"). Remove once fixed upstream.
    (discord.override {
      unwrappedDiscord = discord.unwrappedDiscord.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          info=$out/opt/Discord/resources/build_info.json
          ${lib.getExe jq} --arg root "$out/opt/Discord/modules" \
            '. + { localModulesRoot: $root, disableUpdater: true }' "$info" > "$info.tmp"
          mv "$info.tmp" "$info"
        '';
      });
    })
    hunspellDicts.de_DE
    hunspellDicts.en_US
    (prismlauncher.override {
      additionalPrograms = [ ffmpeg ];
    })
    nextcloud-client
    signal-desktop
    spotify
    vlc
  ];

  programs.thunderbird = {
    enable = true;
    policies.Preferences = {
      "mail.spellcheck.inline" = {
        Value = true;
        Status = "default";
      };
      "spellchecker.dictionary" = {
        Value = "de-DE";
        Status = "default";
      };
    };
  };
}
