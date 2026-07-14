{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nvidia.nix
    ../../modules/sunshine.nix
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

  # Pin the X server at 96 DPI; HiDPI is done via XFCE integer 2x scaling
  # (home-manager). Stops the dummy-plug EDID's physical size double-scaling fonts.
  services.xserver.dpi = 96;

  # The dummy-plug EDID only advertises up to 4K, so X never creates a 5K mode and
  # Moonlight's 5120x2880 request black-screens. Define the mode ourselves and let
  # the NVIDIA driver accept it even though it's not in the EDID.
  services.xserver.monitorSection = ''
    Modeline "5120x2880" 469.00 5120 5168 5200 5280 2880 2883 2891 2960 +hsync -vsync
    Option "DPMS" "false"
  '';
  services.xserver.deviceSection = ''
    Option "ModeValidation" "AllowNonEdidModes,NoMaxPClkCheck,NoEdidMaxPClkCheck,NoVirtualSizeCheck"
  '';
  services.xserver.screenSection = ''
    SubSection "Display"
      Depth 24
      Modes "5120x2880" "3840x2160"
      Virtual 5120 2880
    EndSubSection
  '';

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
