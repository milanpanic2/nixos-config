{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nvidia.nix
    ../../modules/sunshine.nix
    ../../modules/display-5k.nix
    ../../modules/graphical.nix
    ../../modules/k3s.nix
    ../../modules/openssh.nix
    ../../modules/pihole.nix
    ../../modules/tailscale.nix
  ];

  # Kernel version
  boot.kernelPackages = pkgs.linuxPackages_6_18;

  # XFCE desktop (X11 — stays X11 so NVFBC capture keeps working). Works
  # standalone as plain HiDPI XFCE; the Chicago95 look is layered on per-user
  # via modules/chicago95.nix (home-manager) and can be removed independently.
  services.xserver.enable = true;
  services.xserver.desktopManager.xfce.enable = true;
  services.displayManager.defaultSession = "xfce";

  # --- Streaming display (host-specific): XFCE autologin + the dummy-plug 5K
  # mode the NVIDIA driver must accept even though the EDID doesn't advertise it.
  services.displayManager.autoLogin = {
    enable = true;
    user = "mpanic";
  };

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

  environment.systemPackages = with pkgs; [
    wget
    btop

    # XFCE panel tools / editor
    xfce4-pulseaudio-plugin # panel volume control / audio menu
    xfce4-whiskermenu-plugin # flat searchable favorites menu
    mousepad # lightweight GTK text editor

    ghostty

    claude-code

    nil # nix-ide LSP
    nixfmt # nix formatter
    shellcheck # shell linting
    clang-tools # clangd LSP
    python3 # needed by ms-python extension to validate interpreters
    ruff # Python linter/formatter
    pyright # Python type checker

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
