{ ... }:

{
  # nh instead of nix.gc: nix-collect-garbage can only prune by age, nh also keeps a minimum count for rollback
  programs.nh = {
    enable = true;
    flake = "/home/lauser/dotfiles"; # sets NH_FLAKE, so `nh os switch` needs no path
    clean.enable = true;
    clean.dates = "daily"; # default is weekly
    clean.extraArgs = "--keep 3 --keep-since 3d --no-direnv"; # don't wipe project .direnv envs (e.g. papitv)
  };
  systemd.timers.nh-clean.timerConfig.Persistent = true; # catch up if the laptop was off at run time

  # Deduplicate the store via hardlinks
  nix.optimise.automatic = true;
  nix.optimise.dates = [ "weekly" ]; # Default is daily at 03:45; weekly is easier on the laptop SSD

  # /tmp is on disk (no tmpfs: nix builds and emulator overlays would eat RAM), so clean it ourselves
  # One rule, not boot.tmp.cleanOnBoot: that adds its own "D! /tmp" line and duplicate paths get ignored.
  # D = wipe at boot, 10d = daily systemd-tmpfiles-clean sweep of files untouched for 10 days.
  systemd.tmpfiles.rules = [ "D /tmp 1777 root root 10d" ];
}
