{ config, pkgs, ... }:

{
  imports = [
    ../../modules/home/plasma-desktop.nix
    ../../modules/home/opencode.nix
    ../../modules/home/fresh.nix
    ../../modules/home/positron.nix
  ];
  
  home = {
    username = "mpanic2";
    homeDirectory = "/home/mpanic2";
    stateVersion = "26.05";
  };

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings.user = {
      name = "Milan Panic";
      email = "pax7748@gmail.com";
    };
  };

  systemd.user.startServices = "sd-switch";

  programs.firefox = {
    enable = true;
    profiles.default = {
      settings = {
        "ui.systemUsesDarkTheme" = 1; # dark toolbars/menus
        "layout.css.prefers-color-scheme.content-override" = 0; # dark web content

        "gfx.webrender.all" = true;
        "webgl.force-enabled" = true;
        "gfx.webrender.compositor" = false;
        "gfx.webrender.compositor.force-enabled" = false;
        "media.ffmpeg.vaapi.enabled" = true;
        "media.rdd-ffmpeg.enabled" = true;
        "media.hardware-video-decoding.force-enabled" = true;
      };
      extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
        enhanced-h264ify
      ];
    };
  };
}
