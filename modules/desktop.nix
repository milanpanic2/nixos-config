{ config, pkgs, ... }:

{
  # X11 + Openbox
  services.xserver.enable = true;
  services.xserver.windowManager.openbox.enable = true;

  services.displayManager.lightdm.enable = true;
  services.displayManager.autoLogin = {
    enable = true;
    user = "mpanic";
  };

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
    xorg.xsetroot
    xfce.thunar
  ];

  programs.firefox.enable = true;

  services.printing.enable = true;
}
