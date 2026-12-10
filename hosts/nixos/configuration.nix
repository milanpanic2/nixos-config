{ config, pkgs, nixpkgs-kernel, ... }:

let
  # Instantiate the pinned kernel snapshot ourselves so it inherits allowUnfree
  # — boot.kernelPackages drags the NVIDIA kernel modules (nvidia-x11, unfree)
  # from this same set, and legacyPackages would use the input's bare default
  # config and refuse them.
  kernelPkgs = import nixpkgs-kernel {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/archives.nix
    ../../modules/gpu/nvidia.nix
    ../../modules/sunshine.nix
    ../../modules/desktop.nix
    ../../modules/k3s.nix
    ../../modules/openssh.nix
    ../../modules/pihole.nix
    ../../modules/tailscale.nix
  ];

  # Kernel version. Pulled from the independently-pinned nixpkgs-kernel input
  # (see flake.nix), decoupled from the main nixpkgs so kernel moves without a
  # full system bump. On 7.3 (not 6.18) because the onboard MediaTek MT7927
  # (Filogic 380, Wi-Fi 7, PCI 14c3:7927) only gained a driver in mt7925e as of
  # kernel 7.2 — 6.18 leaves the card with no driver bound. NVIDIA 595.x (open
  # modules) ships alongside 7.3 in this same pin, so the capture stack is
  # unaffected. Bump the input's rev in flake.nix for newer patches.
  boot.kernelPackages = kernelPkgs.linuxPackages_7_3;

  # Desktop is KDE Plasma 6 on Wayland — modules/desktop.nix enables plasma6,
  # SDDM-Wayland, and sets it as the default session (shared with paxos). NVIDIA
  # driver + KWin/Vulkan pins are modules/gpu/nvidia.nix. The panel/fonts/cursor/
  # scale live per-user in modules/plasma-desktop.nix (plasma-manager).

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
  networking.firewall.allowedTCPPorts = [
    8079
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

  # Lets generic (non-nix) dynamically-linked binaries run — e.g. the ruff /
  # pyright that uv/pip drop into a project's .venv. The default library set
  # covers the common case; add `programs.nix-ld.libraries` only if a binary
  # errors with "libXXX.so: cannot open shared object file".
  programs.nix-ld.enable = true;

  # Solaar — FOSS Logitech device manager, NO Logitech telemetry. Flips the MX
  # Keys' top row to F1–F12-by-default ("Function/Multimedia Key Inversion")
  # without Logitech's proprietary app (whose host-side override is why Fn+Esc
  # won't stick on the paired slot). This nixpkgs has no services.solaar module,
  # so we install its udev rules here and the package below. The inversion is
  # stored ON the keyboard, so you just launch Solaar once, set it, and quit.
  services.udev.packages = [ pkgs.solaar ];

  environment.systemPackages = with pkgs; [
    wget
    btop

    mousepad # lightweight GTK text editor

    solaar # FOSS Logitech manager — flip MX Keys F-row to F1–F12 (run once)

    reaper # DAW (unfree; allowUnfree is set in flake.nix / below)

    claude-code

    nil # nix-ide LSP
    nixfmt # nix formatter
    shellcheck # shell linting
    clang-tools # clangd LSP
    python3 # needed by ms-python extension to validate interpreters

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
