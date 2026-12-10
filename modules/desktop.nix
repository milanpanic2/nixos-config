{ pkgs, ... }:

# Shared KDE Plasma 6 desktop (Wayland) for every host — GPU-agnostic. Pair it
# with exactly one modules/gpu/*.nix for the host's card. GPU-specific session
# vars (KWIN_DRM_DEVICES, VK_DRIVER_FILES, LIBVA_DRIVER_NAME, …) live in those
# GPU modules, NOT here; NixOS merges their environment.sessionVariables with the
# generic ones below, so the session sees the union no matter which GPU the host
# has. The per-user look (panel/fonts/cursor/scale) is modules/plasma-desktop.nix
# (plasma-manager, imported from each host's home.nix).
{
  # Desktop + login, both on Wayland.
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.displayManager.defaultSession = "plasma";

  # dconf D-Bus service — needed so home-manager can apply theme/cursor settings.
  programs.dconf.enable = true;

  # Keyboard: us + Bulgarian Cyrillic phonetic (QWERTY-mapped). Toggle Alt+Shift.
  services.xserver.xkb = {
    layout = "us,bg";
    variant = ",phonetic";
    options = "grp:alt_shift_toggle";
  };

  # Wayland-native rendering for the non-Qt toolkits — without these, Electron/
  # Firefox fall back to XWayland and look soft on HiDPI. GPU-agnostic, so every
  # host gets them. Set at the system level so the SDDM-launched session actually
  # sources them (home-manager's session vars aren't sourced there).
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # Electron/Chromium: VSCodium, code-server UI, Chrome
    MOZ_ENABLE_WAYLAND = "1"; # Firefox
  };

  fonts.fontconfig = {
    enable = true;
    antialias = true;
    hinting.enable = true;
    hinting.style = "slight";
    subpixel.rgba = "rgb";
    subpixel.lcdfilter = "default";
  };
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    liberation_ttf
    jetbrains-mono
    inter
  ];

  # Audio via PipeWire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  environment.systemPackages = with pkgs; [
    pavucontrol # audio mixer GUI ("PulseAudio Volume Control")
  ];
}
