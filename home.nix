{ config, pkgs, ... }:

{
  home = {
    username = "mpanic";
    homeDirectory = "/home/mpanic";
    stateVersion = "26.05";
  };

  programs.home-manager.enable = true;

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Noto Sans" ];
    monospace = [ "Noto Sans Mono" ];
  };

  # Chicago95 (Windows 95) theme for GTK apps (Thunar, Firefox chrome, etc.)
  gtk = {
    enable = true;
    font = {
      name = "Noto Sans";
      size = 11;
    };
    theme = {
      name = "Chicago95";
      package = pkgs.chicago95;
    };
    iconTheme = {
      name = "Chicago95";
      package = pkgs.chicago95;
    };
  };

  # The X11 cursor is NOT scaled by GTK's window scaling, so set its real pixel
  # size directly. 48 ≈ a normal cursor on a 5K panel; bump to 64 if still small.
  home.pointerCursor = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 48;
    x11.enable = true;
  };

  # XFCE settings, seeded declaratively so the desktop comes up scaled + themed.
  xfconf.settings = {
    # HiDPI: integer 2x scaling with the X server pinned at 96 DPI (desktop.nix).
    xsettings = {
      "Gdk/WindowScalingFactor" = 2;
      "Xft/DPI" = 96;
      "Net/ThemeName" = "Chicago95";
      "Net/IconThemeName" = "Chicago95";
      "Gtk/FontName" = "Noto Sans 11";
    };
    # Window borders/titlebars
    xfwm4 = {
      "general/theme" = "Chicago95";
      "general/title_font" = "Noto Sans Bold 9";
    };
  };

  home.packages = with pkgs; [ code-server ];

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
      userSettings = {
        "telemetry.telemetryLevel" = "off";
        "editor.fontFamily" = "Noto Sans Mono";
        "editor.fontSize" = 16;
        "terminal.integrated.fontFamily" = "Noto Sans Mono";
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nil";
        "redhat.telemetry.enabled" = false;
        "gitlens.telemetry.enabled" = false;
        "workbench.colorTheme" = "Default Dark Modern";
        "workbench.iconTheme" = "material-icon-theme";
        "editor.overtype" = false;
        "python.analysis.typeCheckingMode" = "basic";
        "python.analysis.diagnosticSeverityOverrides" = {
          "reportOptionalMemberAccess" = "warning";
        };
        "python.languageServer" = "Pyright";
        "python.analysis.autoImportCompletions" = true;
        "python.analysis.diagnosticMode" = "workspace";
        "python.analysis.autoSearchPaths" = true;
        "python.analysis.useLibraryCodeForTypes" = true;
        "python.analysis.inlayHints.callArgumentNames" = "all";
        "python.analysis.inlayHints.functionReturnTypes" = true;
        "python.analysis.inlayHints.variableTypes" = true;
        "python.analysis.inlayHints.pytestParameters" = true;
        "editor.formatOnPaste" = true;
        "editor.formatOnType" = true;
        "editor.formatOnSave" = true;
        "editor.inlayHints.enabled" = "onUnlessPressed";
        "editor.stickyScroll.enabled" = true;
        "editor.bracketPairColorization.enabled" = true;
        "editor.guides.bracketPairs" = "active";
        "editor.parameterHints.enabled" = true;
        "editor.parameterHints.cycle" = true;
        "editor.suggest.localityBonus" = true;
        "editor.suggest.showStatusBar" = true;
        "editor.suggest.preview" = true;
        "editor.suggestSelection" = "recentlyUsedByPrefix";
        "pyright.completeFunctionParens" = true;
        "workbench.editor.wrapTabs" = true;
        "workbench.editor.tabSizing" = "fit";
        "workbench.editor.limit.enabled" = true;
        "workbench.editor.limit.value" = 10;
        "workbench.editor.limit.perEditorGroup" = true;
        "workbench.editor.limit.excludeDirty" = true;
        "yaml.schemas" = {
          "kubernetes" = [
            "manifests/namespaces/**/*.yaml"
            "manifests/argocd/**/*.yaml"
            "manifests/cert-manager/**/*.yaml"
            "manifests/metallb/**/*.yaml"
            "manifests/monitoring/**/*.yaml"
            "manifests/nvidia-device-plugin/**/*.yaml"
          ];
        };
        "[yaml]" = {
          "editor.defaultFormatter" = "redhat.vscode-yaml";
        };
        "[python]" = {
          "editor.defaultFormatter" = "charliermarsh.ruff";
          "editor.codeActionsOnSave" = {
            "source.organizeImports.ruff" = "explicit";
          };
        };
      };
    };
  };
}
