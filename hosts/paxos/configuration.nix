{ config, pkgs, nixpkgs-kernel, nur, ... }:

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
    ../../modules/system/gpu/amd.nix
    ../../modules/system/desktop.nix
    ../../modules/system/openssh.nix
    ../../modules/system/tailscale.nix
  ];

  nixpkgs.overlays = [ nur.overlays.default ];

  boot.kernelPackages = kernelPkgs.linuxPackages_7_3;
  
  services.displayManager.autoLogin.enable = false;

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

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    wget
    btop

    jetbrains.idea-oss
    jetbrains.pycharm-oss

    reaper # DAW

    claude-code

    nil # nix-ide LSP
    nixfmt # nix formatter
    shellcheck # shell linting
    clang-tools # clangd LSP
    python3 # needed by basedpyright
  ];

  # Keep /etc/nixos owned by mpanic2 across rebuilds.
  systemd.tmpfiles.rules = [
    "Z /etc/nixos 0755 mpanic2 users -"
  ];
}
