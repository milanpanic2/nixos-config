{ config, pkgs, ... }:

{
  # X11 + XFCE (full DE, stays X11 long-term so NVFBC capture keeps working)
  services.xserver.enable = true;
  services.xserver.desktopManager.xfce.enable = true;

  # dconf D-Bus service — needed so home-manager can apply theme/cursor settings.
  programs.dconf.enable = true;

  services.displayManager.sddm.enable = true;
  services.displayManager.defaultSession = "xfce";
  services.displayManager.autoLogin = {
    enable = true;
    user = "mpanic";
  };

  # Keep the X server at 96 DPI and do HiDPI via XFCE's integer 2x window scaling
  # (set in home-manager xfconf). Forcing 96 here stops the dummy-plug EDID's
  # physical size from producing a weird auto-DPI that double-scales fonts.
  services.xserver.dpi = 96;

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
      Modes "5120x2880" "3840x2160"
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
    chicago95 # Windows 95 GTK + icon + xfwm4 theme
    pavucontrol # audio mixer GUI ("PulseAudio Volume Control")
    xfce.xfce4-pulseaudio-plugin # panel volume control / audio menu
    xfce.xfce4-whiskermenu-plugin # flat searchable favorites menu (add to panel)
    xfce.mousepad # lightweight GTK text editor (GTK, scales cleanly — replaces Kate)
    # (thunar, appearance/display/WM settings, and the classic Applications
    #  Menu all ship with XFCE)
  ];

  programs.firefox.enable = true;
}
