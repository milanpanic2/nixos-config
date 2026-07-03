{ config, pkgs, ... }:

{
  services.tailscale = {
    enable = true;
    # "server" turns on IP forwarding so this host can advertise the LAN subnet
    # (192.168.8.0/24) to the tailnet — lets VPN clients reach LAN services like
    # Kong (192.168.8.10) and the Pi-hole once routes are approved.
    useRoutingFeatures = "server";
    # openFirewall (default true) opens the WireGuard UDP port for tailscaled.
  };

  # Trust the tailnet interface so the firewall doesn't drop DNS (:53) or other
  # traffic coming from VPN clients. Pi-hole already listens on 0.0.0.0:53 and
  # accepts non-local queries (FTLCONF_dns_listeningMode = "all"), so it answers
  # on this host's Tailscale IP automatically.
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # CLI available for `tailscale up`, status, etc.
  environment.systemPackages = [ pkgs.tailscale ];
}
