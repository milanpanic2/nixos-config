{ pkgs, ... }:

# Shared KDE Plasma 6 desktop (Wayland) for every host — GPU-agnostic.
{
  # Desktop + login, both on Wayland.
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.displayManager.defaultSession = "plasma";

  # dconf D-Bus service — needed so home-manager can apply theme/cursor settings.
  programs.dconf.enable = true;

  # Keyboard groups, cycled with Alt+Shift (in order):
  #   us                – plain US QWERTY
  #   bg(phonetic)      – Bulgarian Cyrillic, QWERTY-mapped
  #   rs                – Serbian Cyrillic (QWERTZ, the rs default)
  #   rs(latin)         – Serbian Latin (QWERTZ, with č/ć/š/ž/đ)
  services.xserver.xkb = {
    layout = "us,bg,rs,rs";
    variant = ",phonetic,,latin";
    options = "grp:alt_shift_toggle";
  };

  # Wayland-native rendering for the non-Qt toolkits — without these, Electron/
  # Firefox fall back to XWayland and look soft on HiDPI. GPU-agnostic, so every
  # host gets them. Set at the system level so the SDDM-launched session actually
  # sources them (home-manager's session vars aren't sourced there).
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # Electron/Chromium: VSCodium, Chrome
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
