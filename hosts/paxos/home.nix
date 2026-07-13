{ config, pkgs, lib, ... }:

{
  home = {
    username = "mpanic2";
    homeDirectory = "/home/mpanic2";
    stateVersion = "25.11";
  };

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    userName = "Milan Panic";
    userEmail = "pax7748@gmail.com";
  };

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Noto Sans" ];
    monospace = [ "Noto Sans Mono" ];
  };

  gtk.enable = true;

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      font-name = "Noto Sans 12";
      monospace-font-name = "Noto Sans Mono 12";
      document-font-name = "Noto Sans 12";
      font-antialiasing = "rgba";
      font-hinting = "slight";
    };

    "org/gnome/desktop/session" = {
      idle-delay = lib.hm.gvariant.mkUint32 0;
    };

    "org/gnome/settings-daemon/plugins/power" = {
      sleep-inactive-ac-type = "nothing";
    };

    "org/gnome/desktop/screensaver" = {
      lock-enabled = false;
    };
  };

  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        jnoortheen.nix-ide
        redhat.vscode-yaml
        ms-kubernetes-tools.vscode-kubernetes-tools
        tim-koehler.helm-intellisense
        ms-python.python
        ms-pyright.pyright
        charliermarsh.ruff
        timonwong.shellcheck
        zainchen.json
        pkief.material-icon-theme
      ];
      userSettings = {
        "telemetry.telemetryLevel"                    = "off";
        "redhat.telemetry.enabled"                    = false;
        "nix.enableLanguageServer"                    = true;
        "nix.serverPath"                              = "nil";
        "workbench.colorTheme"                        = "Default Dark Modern";
        "workbench.iconTheme"                         = "material-icon-theme";
        "python.analysis.typeCheckingMode"            = "basic";
        "python.languageServer"                       = "Pyright";
        "python.analysis.autoImportCompletions"       = true;
        "python.analysis.diagnosticMode"              = "workspace";
        "python.analysis.inlayHints.callArgumentNames" = "all";
        "python.analysis.inlayHints.functionReturnTypes" = true;
        "python.analysis.inlayHints.variableTypes"   = true;
        "editor.formatOnSave"                         = true;
        "editor.inlayHints.enabled"                   = "onUnlessPressed";
        "editor.stickyScroll.enabled"                 = true;
        "editor.bracketPairColorization.enabled"      = true;
        "editor.guides.bracketPairs"                  = "active";
        "editor.suggest.localityBonus"                = true;
        "editor.suggest.preview"                      = true;
        "pyright.completeFunctionParens"              = true;
        "yaml.schemas" = {
          "kubernetes" = [ "manifests/**/*.yaml" ];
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
