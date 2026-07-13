{ config, pkgs, nixpkgs-stable, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/openssh.nix
    ../../modules/desktop.nix
    # ../../modules/nvidia.nix
    # ../../modules/sunshine.nix
    # ../../modules/k3s.nix
    # ../../modules/pihole.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_6_18;
  system.stateVersion = "25.11";

  networking.hostName = "nixos";
  networking.firewall.allowedTCPPorts = [ 8079 8090 ];

  time.timeZone = "Europe/Sofia";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "bg_BG.UTF-8";
    LC_IDENTIFICATION = "bg_BG.UTF-8";
    LC_MEASUREMENT = "bg_BG.UTF-8";
    LC_MONETARY = "bg_BG.UTF-8";
    LC_NAME = "bg_BG.UTF-8";
    LC_NUMERIC = "bg_BG.UTF-8";
    LC_PAPER = "bg_BG.UTF-8";
    LC_TELEPHONE = "bg_BG.UTF-8";
    LC_TIME = "bg_BG.UTF-8";
  };

  users.users.mpanic = {
    isNormalUser = true;
    description = "Milan Panic";
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
      "video"
      "render"
      "uinput"
      "k3s"
    ];
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  services.displayManager.autoLogin = {
    enable = true;
    user = "mpanic";
  };

  environment.systemPackages = with pkgs; [
    wget
    btop
    ghostty
    claude-code

    # LSP / tooling (needed by VSCodium extensions)
    nil
    nixfmt
    shellcheck
    clang-tools
    python3
    ruff
    pyright

    (llama-cpp.override { cudaSupport = true; })
  ];
}
