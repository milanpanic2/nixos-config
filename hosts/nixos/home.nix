{ config, pkgs, ... }:

# The web editor (code-server) replaces the local VSCodium: the same settings
# (written into its user-data-dir below) and the same extensions, built here as
# a Nix store tree and copied into code-server's extensions dir on start. Using
# Nix-packaged extensions sidesteps code-server's usual Open VSX limitation —
# the Microsoft ones (Python/Pyright/Jupyter) come straight from nixpkgs.
let
  codeServerExtensions = pkgs.buildEnv {
    name = "code-server-extensions";
    pathsToLink = [ "/share/vscode/extensions" ];
    paths = with pkgs.vscode-extensions; [
      charliermarsh.ruff
      jnoortheen.nix-ide
      redhat.vscode-yaml
      timonwong.shellcheck
      llvm-vs-code-extensions.vscode-clangd
      ms-python.python
      detachhead.basedpyright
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
in
{
  imports = [
    ../../modules/plasma-desktop.nix # Plasma panel + fonts + scale (plasma-manager)
    ../../modules/opencode.nix # opencode AI agent → local vLLM (qwen3.8-27b)
    ../../modules/nixvim.nix # Neovim, fully configured in Nix (nixvim)
    ../../modules/fresh.nix # Fresh: non-modal terminal editor; config is live-editable + git-tracked
  ];

  # 3840x2560 3:2 panel (~28"). 1.75 is the comfortable point here; 2.0 is
  # oversized on this size, 1.5 too small. The slider in System Settings stays
  # authoritative and sticks, so this value only SEEDS a fresh machine — change
  # it live, not here, unless you're provisioning from scratch.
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

  # Fonts (family) are centralized in modules/fonts.nix → config.desktop.fonts.*,
  # applied to every user via home-manager.sharedModules. Change the typeface
  # there, not here.

  # HiDPI scaling, cursor size, fonts, and the panel are all handled declaratively
  # by modules/plasma-desktop.nix now. Wayland scales compositor-side, so the old
  # XFCE/X11 xfconf + XSETTINGS cursor juggling (and its DPI mismatches) is gone.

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
      # Refresh the extensions dir from the Nix-built set on each start. A writable
      # copy, because store paths are read-only and code-server writes metadata in
      # here; -L dereferences the buildEnv symlinks, --no-preserve=mode unlocks them.
      ExecStartPre = [
        "${pkgs.coreutils}/bin/rm -rf /home/mpanic/.local/share/code-server/extensions"
        "${pkgs.coreutils}/bin/cp -rL --no-preserve=mode ${codeServerExtensions}/share/vscode/extensions /home/mpanic/.local/share/code-server/extensions"
      ];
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

  # code-server reads its settings from <user-data-dir>/User/settings.json. This
  # is the old VSCodium config, now owned here so the web editor matches. (If you
  # change a setting in the web UI it won't stick — this file is Nix-managed, like
  # VSCodium's was.) The matching extensions are installed by the service above.
  xdg.configFile."VSCodium/User/settings.json".text = builtins.toJSON {
    "workbench.colorTheme" = "Default Dark+";
    "workbench.iconTheme" = "material-icon-theme";

    # Family and sizes from modules/fonts.nix (the single source of truth).
    "editor.fontFamily" = "'${config.desktop.fonts.mono}', monospace";
    "editor.fontSize" = config.desktop.fonts.sizes.editor;
    "terminal.integrated.fontSize" = config.desktop.fonts.sizes.editor;

    # Format on save: ruff for Python, the YAML extension for YAML.
    "editor.formatOnSave" = true;
    "[python]" = {
      "editor.defaultFormatter" = "charliermarsh.ruff";
      "editor.codeActionsOnSave"."source.organizeImports.ruff" = "explicit";
    };
    "[yaml]"."editor.defaultFormatter" = "redhat.vscode-yaml";

    # Language servers. basedpyright (same as Neovim) owns Python; the ms-python
    # language server is turned off so the two don't both run.
    "python.languageServer" = "None";
    "basedpyright.analysis.typeCheckingMode" = "standard";
    "basedpyright.analysis.diagnosticMode" = "openFilesOnly";
    "basedpyright.analysis.autoImportCompletions" = true;
    "nix.enableLanguageServer" = true;
    "nix.serverPath" = "nil";

    # No telemetry.
    "telemetry.telemetryLevel" = "off";
    "redhat.telemetry.enabled" = false;
  };
}
