{ ... }:

{
  # Only reachable locally (localhost:8081); the port is not opened in the firewall.
  # allowOrigin "*" lets the browser extension talk to the local server.
  services.languagetool = {
    enable = true;
    public = false;
    allowOrigin = "*";
  };
}
