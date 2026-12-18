{ config, pkgs, ... }:

#  WHY NOT `programs.positron`? Positron actively manages its OWN extensions.
{
  home.packages = [ pkgs.positron-bin ];

  # Declarative, immutable user settings. Telemetry disabled from home-manager settings (see below).
  # 
  xdg.configFile."Positron/User/settings.json".text = builtins.toJSON {
    "workbench.colorTheme" = "Default Dark+";
    "editor.minimap.enabled" = true;

    # Fonts from modules/fonts.nix.
    "editor.fontFamily" = "'${config.desktop.fonts.mono}', monospace";
    "editor.fontSize" = config.desktop.fonts.sizes.editor;
    "terminal.integrated.fontSize" = config.desktop.fonts.sizes.editor;

    # Telemetry OFF.
    "telemetry.telemetryLevel" = "off";
    "redhat.telemetry.enabled" = false;

    # Python — Positron bootstraps the pyrefly extension, but its bundled ELF
    # won't run on NixOS. Repoint to nixos managed pyrefly
    "pyrefly.lspPath" = "${pkgs.pyrefly}/bin/pyrefly";
    "python.pyrefly.disableLanguageServices" = false;

    # Ruff (bootstrapped by Positron).
    "ruff.importStrategy" = "fromEnvironment";
    "[python]" = {
      "editor.defaultFormatter" = "charliermarsh.ruff";
      "editor.formatOnSave" = false;
    };
  };
}
