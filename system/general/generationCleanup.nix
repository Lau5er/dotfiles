{ ... }:

{
  nix.gc.automatic = true;
  nix.gc.options = "--delete-older-than 7d";
  systemd.timers.nix-gc.timerConfig.Persistent = true;

  # Deduplicate the store via hardlinks
  nix.optimise.automatic = true;
  nix.optimise.dates = [ "weekly" ]; # Default is daily at 03:45; weekly is easier on the laptop SSD
}
