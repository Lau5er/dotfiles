{ pkgs, ... }:

let
  # UGREEN NAS address (via Tailscale)
  ugreenHost = "100.90.134.75";
in

{
  # ---------------------------------------------------------
  # iSCSI & NAS configuration (laptop-friendly)
  # ---------------------------------------------------------

  boot.kernelModules = [ "iscsi_tcp" ];

  services.openiscsi = {
    enable = true;
    # IMPORTANT: this name must never change!
    # Keep it across NixOS reinstalls, otherwise the NAS no longer recognises
    # this client. Only one machine may use this target (ext4 is not a cluster FS).
    name = "iqn.2024-11.com.nixos:laptop-client";
    discoverPortal = ugreenHost;

    # Fix for Wi-Fi drops / disconnects:
    extraConfig = ''
      # When the connection drops, wait 120 s before failing the disk.
      # The default is often only 5-15 s, which is too short on Wi-Fi.
      node.session.timeo.replacement_timeout = 120

      # Check the connection every 5 s (heartbeat)
      node.conn[0].timeo.noop_out_interval = 5
      
      # Reconnect if a heartbeat gets no answer within 5 s
      node.conn[0].timeo.noop_out_timeout = 5
    '';
  };

  # Login service (tuned so it doesn't get in the way when away from home)
  systemd.services.iscsi-login-ugreen = {
    description = "Login to UGREEN iSCSI target";
    after = [ "network-online.target" "iscsid.service" ];
    wants = [ "network-online.target" "iscsid.service" ];
    before = [ "remote-fs.target" ];
    # Give up after 5 tries in 10 min when the NAS is unreachable (e.g. away from home)
    unitConfig = { StartLimitIntervalSec = 600; StartLimitBurst = 5; };

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;

      # 1. Make sure the network is actually up
      ExecStartPre = "${pkgs.iputils}/bin/ping -c 1 -W 5 ${ugreenHost}";

      # 2. All-in-one command:
      # -m discovery: look for targets
      # --login: log in right away when targets are found.
      # This avoids the "No records found" (19) error gap.
      ExecStart = "${pkgs.openiscsi}/bin/iscsiadm -m discovery -t sendtargets -p ${ugreenHost} --login";

      # Log out on shutdown
      ExecStop = "${pkgs.openiscsi}/bin/iscsiadm -m node -p ${ugreenHost} --logout";

      Restart = "on-failure";
      RestartSec = "60s";
    };
    wantedBy = [ "multi-user.target" ];
  };

  # Mount point
  fileSystems."/home/lauser/NAS-Backup" = {
    device = "/dev/disk/by-uuid/01cbd554-e74b-4851-862e-cf0fda499ad9"; 
    fsType = "ext4";
    options = [
      "_netdev" # network device
      "nofail" # keep booting if it's missing (important)
      "x-systemd.automount" # only connect on first access
      "x-systemd.idle-timeout=600" # unmount after 10 min idle (saves power)
      "x-systemd.device-timeout=5s" # give up after 5 s if the device is missing (instead of 90)
      "errors=remount-ro"
    ];
  };
}
