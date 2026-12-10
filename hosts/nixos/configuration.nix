{ config, pkgs, nixpkgs-kernel, ... }:

let
  kernelPkgs = import nixpkgs-kernel {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system/archives.nix
    ../../modules/system/gpu/nvidia.nix
    ../../modules/system/sunshine.nix
    ../../modules/system/desktop.nix
    ../../modules/system/k3s.nix
    ../../modules/system/openssh.nix
    ../../modules/system/pihole.nix
    ../../modules/system/tailscale.nix
  ];

  boot.kernelPackages = kernelPkgs.linuxPackages_7_3;
  
  # Streaming box: auto-login straight into the Plasma Wayland session.
  # services.displayManager.autoLogin = {
  #   enable = true;
  #   user = "mpanic";
  # };
  services.displayManager.autoLogin.enable = false;

  # Headless streaming box — never suspend.
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowSuspendThenHibernate = "no";
    AllowHybridSleep = "no";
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
      #  thunderbird
    ];
  };

  networking.hostName = "nixos";

  # Host-specific k3s settings consumed by ../../modules/system/k3s.nix.
  homelab.k3s = {
    tlsSans = [
      "100.93.156.114" # tailscale IP
      "nixos-1" # tailscale MagicDNS hostname
    ];
    # PVC storage on /home rather than root.
    storagePath = "/home/k3s-storage";
  };

  networking.firewall.allowedTCPPorts = [
    8090
  ];

  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    remotePlay.openFirewall = true;
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Lets generic (non-nix) dynamically-linked binaries run — e.g.
  # ruff / pyright that uv/pip drop into a project's .venv.
  programs.nix-ld.enable = true;

  # Solaar — FOSS Logitech device manager, NO Logitech telemetry.
  services.udev.packages = [ pkgs.solaar ];

  environment.systemPackages = with pkgs; [
    wget
    btop

    jetbrains.idea-oss
    jetbrains.pycharm-oss

    solaar # FOSS Logitech device manager

    reaper # DAW

    claude-code

    nil # nix-ide LSP
    nixfmt # nix formatter
    shellcheck # shell linting
    clang-tools # clangd LSP
    python3 # needed by basedpyright

    (llama-cpp.override { cudaSupport = true; })
  ];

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
}
