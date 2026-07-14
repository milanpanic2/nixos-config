{ config, pkgs, ... }:

# paxos — hometown Moonlight client. AMD GPU, KDE Plasma, joins the tailnet as a
# plain client (the subnet router lives on `nixos`).
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/graphical.nix
    ../../modules/plasma.nix
    ../../modules/openssh.nix
    ../../modules/tailscale.nix
  ];

  networking.hostName = "paxos";

  time.timeZone = "Europe/Belgrade";

  # Plain Tailscale client — no subnet routing here.
  services.tailscale.enable = true;

  users.users.mpanic2 = {
    isNormalUser = true;
    description = "Milan Panic";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "render"
      "input"
    ];
  };

  environment.systemPackages = with pkgs; [
    wget
    btop
    moonlight-qt # Moonlight streaming client — reaches `nixos`/Sunshine
  ];

  # Keep /etc/nixos owned by mpanic2 across rebuilds.
  systemd.tmpfiles.rules = [
    "Z /etc/nixos 0755 mpanic2 users -"
  ];
}
