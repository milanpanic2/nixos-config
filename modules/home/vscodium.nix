{ config, pkgs, ... }:

# VSCodium — the local GUI editor, installed and configured by home-manager.
# Deliberately minimal: four languages (Nix, YAML, Kubernetes, Helm) plus the
# minimap (the reason it's kept — trivial log scrolling). Nothing else.
# home-manager installs and registers the extensions itself, so they just work.
{
  programs.vscodium = {
    enable = true;
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        jnoortheen.nix-ide # Nix language + nil LSP
        redhat.vscode-yaml # YAML LSP — drives the K8s manifest schema
        ms-kubernetes-tools.vscode-kubernetes-tools # Kubernetes (+ `helm` language)
        tim-koehler.helm-intellisense # Helm chart/template awareness
      ];

      userSettings = {
        "workbench.colorTheme" = "Default Dark+";
        "editor.minimap.enabled" = true; # the reason VSCodium is here

        # Fonts from modules/fonts.nix (the single source of truth).
        "editor.fontFamily" = "'${config.desktop.fonts.mono}', monospace";
        "editor.fontSize" = config.desktop.fonts.sizes.editor;
        "terminal.integrated.fontSize" = config.desktop.fonts.sizes.editor;

        "editor.formatOnSave" = true;
        "[yaml]"."editor.defaultFormatter" = "redhat.vscode-yaml";

        # Nix LSP (nil).
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "${pkgs.nil}/bin/nil";

        # Kubernetes/Helm tool paths.
        "vs-kubernetes" = {
          "vs-kubernetes.kubectl-path" = "${pkgs.kubectl}/bin/kubectl";
          "vs-kubernetes.helm-path" = "${pkgs.kubernetes-helm}/bin/helm";
        };

        # YAML split: Helm templates -> `helm` language (so the YAML server
        # doesn't choke on {{ }}); real K8s manifests -> bundled Kubernetes schema.
        "files.associations" = {
          "**/templates/**/*.yaml" = "helm";
          "**/templates/**/*.tpl" = "helm";
          "**/_helpers.tpl" = "helm";
        };
        "yaml.schemas"."kubernetes" = [ "*.yaml" "*.yml" ];

        "telemetry.telemetryLevel" = "off";
        "redhat.telemetry.enabled" = false;
      };
    };
  };
}
