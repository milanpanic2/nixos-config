{ config, pkgs, ... }:

{
  imports = [
    ../../modules/chicago95.nix # GTK/XFCE Chicago95 theme (HiDPI)
  ];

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

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Noto Sans" ];
    monospace = [ "Noto Sans Mono" ];
  };

  # HiDPI for the 5K panel: integer 2x window scaling with the X server pinned at
  # 96 DPI (see the host's services.xserver.dpi). This is display/host-specific
  # and theme-independent — plain XFCE stays HiDPI even without chicago95.nix.
  xfconf.settings = {
    xsettings = {
      "Gdk/WindowScalingFactor" = 2;
      "Xft/DPI" = 96;
      # GTK apps (Firefox, Ghostty, mousepad, Thunar) draw their own client-side
      # cursors and read the size from XSETTINGS, not from the X server cursor
      # that home.pointerCursor sizes. Without this they fall back to ~24px and
      # look tiny. 43 is the visual match to the 48px desktop cursor under this
      # panel's scaling (the Adwaita theme's discrete sizes make 42/43 the two
      # nearest steps). Keep the theme name in sync with home.pointerCursor.name.
      "Gtk/CursorThemeName" = "Adwaita";
      "Gtk/CursorThemeSize" = 43;
    };
    # The panel does NOT honor Gdk/WindowScalingFactor, so set px sizes by hand.
    "xfce4-panel" = {
      "panels/panel-1/size" = 26; # bar thickness
      "panels/panel-1/icon-size" = 16; # tray/plugin icons
    };
  };

  # X11 cursor isn't scaled by GTK, so set its real pixel size directly.
  home.pointerCursor = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 48;
    x11.enable = true;
  };

  home.packages = with pkgs; [
    code-server
    jetbrains.idea-oss # IntelliJ IDEA Community successor (open-source build)
    jetbrains.pycharm-oss # PyCharm Community successor (open-source build)
  ];

  systemd.user.startServices = "sd-switch";

  systemd.user.services.code-server = {
    Unit.Description = "code-server";
    Install.WantedBy = [ "default.target" ];
    Service = {
      ExecStartPre = "${pkgs.code-server}/bin/code-server --install-extension pkief.material-icon-theme";
      ExecStart = "${pkgs.code-server}/bin/code-server --bind-addr 0.0.0.0:8079 --auth password --user-data-dir /home/mpanic/.config/VSCodium";
      Restart = "on-failure";
      Environment = [
        "HELM_PLUGINS=${pkgs.kubernetes-helmPlugins.helm-diff}"
        "KUBECONFIG=/etc/rancher/k3s/k3s.yaml"
      ];
    };
  };

  programs.firefox = {
    enable = true;
    profiles.default = {
      settings = {
        "ui.systemUsesDarkTheme" = 1; # dark toolbars/menus
        "layout.css.prefers-color-scheme.content-override" = 0; # dark web content

        # Hardware acceleration on NVIDIA. WebRender/WebGL otherwise fall back to
        # CPU software rasterization when VRAM is tight (the box shares the GPU
        # with llama-server) — that's what pegged cores on Google Maps' WebGL
        # tiles. force-enabled bypasses the driver blocklist so it stays on GPU.
        "gfx.webrender.all" = true;
        "gfx.webrender.compositor.force-enabled" = true;
        "webgl.force-enabled" = true;

        # GPU video decode via nvidia-vaapi-driver (already in the store). Needs
        # the LIBVA_DRIVER_NAME/NVD_BACKEND env in modules/nvidia.nix to work.
        "media.ffmpeg.vaapi.enabled" = true;
        "media.rdd-ffmpeg.enabled" = true;
        "media.hardware-video-decoding.force-enabled" = true;
      };
    };
  };

  programs.vscodium = {
    enable = true;
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        charliermarsh.ruff
        jnoortheen.nix-ide
        redhat.vscode-yaml
        timonwong.shellcheck
        llvm-vs-code-extensions.vscode-clangd
        ms-python.python
        ms-pyright.pyright
        ms-python.debugpy
        ms-toolsai.jupyter
        ms-toolsai.jupyter-renderers
        ms-toolsai.jupyter-keymap
        ms-kubernetes-tools.vscode-kubernetes-tools
        tim-koehler.helm-intellisense
        zainchen.json
        pkief.material-icon-theme
      ];
    };
  };
}
