{ config, pkgs, ... }:

{
  home = {
    username = "mpanic";
    homeDirectory = "/home/mpanic";
    stateVersion = "26.05";
  };

  programs.home-manager.enable = true;

  programs.git = {
    # add this
    enable = true;
    #  userName = "Milan Panic";
    # userEmail = "you@example.com";
  };

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Noto Sans" ];
    monospace = [ "Noto Sans Mono" ];
  };

  # GTK font settings (for Thunar, Firefox, etc.)
  gtk = {
    enable = true;
    font = {
      name = "Noto Sans";
      size = 11;
    };
    theme = {
      name = "Adwaita-dark";
    };
    gtk4.theme = null;
  };

  # Cursor size for HiDPI (default 24 is tiny at 4K)
  home.pointerCursor = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 36;
    x11.enable = true;
  };

  # Openbox config files → ~/.config/openbox/
  xdg.configFile."openbox/menu.xml".source = ./openbox/menu.xml;
  xdg.configFile."openbox/rc.xml".source = ./openbox/rc.xml;
  xdg.configFile."openbox/autostart".source = ./openbox/autostart;

  # tint2 panel config → ~/.config/tint2/tint2rc
  xdg.configFile."tint2/tint2rc".source = ./openbox/tint2rc;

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
