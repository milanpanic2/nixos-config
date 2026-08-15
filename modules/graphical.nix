{ config, pkgs, ... }:

# DE-agnostic graphical base. Anything a host needs to reach a themed login +
# working audio/fonts, regardless of which desktop it runs. Pair with exactly
# one DE module (xfce.nix / plasma.nix).
{
  # Login manager (works for both the XFCE X11 session and the Plasma Wayland one).
  services.displayManager.sddm.enable = true;

  # dconf D-Bus service — needed so home-manager can apply theme/cursor settings.
  programs.dconf.enable = true;

  # Keyboard layout (used by both X11 and Wayland sessions).
  # us + Bulgarian Cyrillic phonetic (QWERTY-mapped). Toggle with Alt+Shift.
  services.xserver.xkb = {
    layout = "us,bg";
    variant = ",phonetic";
    options = "grp:alt_shift_toggle";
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
