{ config, pkgs, ... }:

{
  # X11 + Openbox
  services.xserver.enable = true;
  services.xserver.windowManager.openbox.enable = true;

  services.displayManager.sddm.enable = true;
  services.displayManager.autoLogin = {
    enable = true;
    user = "mpanic";
  };

  # 4K at 150% scaling (DPI 144 = 96 × 1.5)
  # 5K at 200% scaling (DPI 192)
  services.xserver.dpi = 192;

  # The dummy-plug EDID only advertises up to 4K, so X never creates a 5K mode
  # and Moonlight's 5120x2880 request black-screens. Define the mode ourselves and
  # let the NVIDIA driver accept it even though it's not in the EDID.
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
      Modes "3840x2160" "5120x2880"
      Virtual 5120 2880
    EndSubSection
  '';

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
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

  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowSuspendThenHibernate = "no";
    AllowHybridSleep = "no";
  };

  # Enable sound with pipewire.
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
    tint2
    xsetroot
    thunar
    lxappearance # GTK theme/font/icon settings
    arandr # display/resolution settings (GUI for xrandr)
    obconf # Openbox window manager settings
    pavucontrol # audio settings
  ];

  programs.firefox.enable = true;

  services.printing.enable = true;
}
