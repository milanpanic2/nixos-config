{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/openssh.nix
    ../../modules/desktop.nix
  ];

  system.stateVersion = "25.11";

  networking.hostName = "paxos";

  time.timeZone = "Europe/Belgrade";

  users.users.mpanic2 = {
    isNormalUser = true;
    description = "Milan Panic";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  environment.systemPackages = with pkgs; [
    claude-code

    # LSP / tooling (needed by VSCodium extensions)
    nil
    nixfmt
    shellcheck
    clang-tools
    python3
    ruff
  ];

  # Keep /etc/nixos owned by mpanic2 across rebuilds
  systemd.tmpfiles.rules = [
    "Z /etc/nixos 0755 mpanic2 users -"
  ];

  services.tailscale.enable = true;
}
