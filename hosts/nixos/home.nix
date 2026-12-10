{ config, pkgs, ... }:

{
  imports = [
    ../../modules/home/plasma-desktop.nix
    ../../modules/home/opencode.nix
    ../../modules/home/fresh.nix
    ../../modules/home/vscodium.nix
  ];

  desktop.scale = 1.75;

  home = {
    username = "mpanic";
    homeDirectory = "/home/mpanic";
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

        # Hardware acceleration on NVIDIA. WebRender/WebGL otherwise falls back to
        # CPU software rasterization force-enabled bypasses the driver blocklist so
        # it stays on GPU.
        "gfx.webrender.all" = true;
        "webgl.force-enabled" = true;
        "gfx.webrender.compositor" = false;
        "gfx.webrender.compositor.force-enabled" = false;

        # GPU video decode via nvidia-vaapi-driver (already in the store). Needs
        # the LIBVA_DRIVER_NAME/NVD_BACKEND env in modules/gpu/nvidia.nix to work.
        "media.ffmpeg.vaapi.enabled" = true;
        "media.rdd-ffmpeg.enabled" = true;
        "media.hardware-video-decoding.force-enabled" = true;
      };
    };
  };
}
