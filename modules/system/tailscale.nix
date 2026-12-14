{ config, pkgs, ... }:

{
  services.tailscale = {
    enable = true;
    # for server: sudo tailscale up --advertise-routes=192.168.8.1/32,192.168.8.2/32 + Tailscale admin advertised routes enabled
    # for clients: tailscale up --accept-routes
    useRoutingFeatures = "server";
  };

  # Trust the tailnet interface so the firewall doesn't drop traffic coming from
  # VPN clients (ingress on :80/:443, the k3s API on :6443, etc.).
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # CLI available for `tailscale up`, status, etc.
  environment.systemPackages = [ pkgs.tailscale ];
}
