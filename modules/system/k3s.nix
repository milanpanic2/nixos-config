{ config, pkgs, lib, ... }:
# Generic k3s server module. Everything host-specific is lifted into the
# `homelab.k3s` options below. Only ever touch it from the host's configuration.nix.
let
  kubeletConfig = pkgs.writeText "k3s-kubelet-config.yaml" ''
    apiVersion: kubelet.config.k8s.io/v1beta1
    kind: KubeletConfiguration
    imageGCHighThresholdPercent: 60
    imageGCLowThresholdPercent: 40
    imageMaximumGCAge: "168h"
  '';
in
{
  options.homelab.k3s = {
    tlsSans = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
      example = [ "nixos-1" "100.93.156.114" ];
      description = ''
        Extra Subject Alternative Names baked into the apiserver TLS cert. List
        every address a client (kubectl, etc.) will use to reach the API — LAN
        IP, tailscale IP, hostname, or a VPS's public DNS name. A missing entry
        makes clients reject the cert ("x509: valid for X, not Y"); an unused
        extra entry is harmless. Prefer stable names over DHCP IPs.
      '';
    };
    storagePath = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/rancher/k3s/storage";
      example = "/home/k3s-storage";
      description = ''
        local-path-provisioner PVC storage dir (--default-local-storage-path).
        Point this at the host's big/data disk. The default keeps it under the
        k3s data-dir, which is correct for a single-disk host (e.g. a VPS).
      '';
    };
  };

  config = {
  environment.systemPackages = with pkgs; [
    kubectl
    kubernetes-helm
    k9s
    kubectx
    kubefwd
  ];

  services.k3s = {
    enable = true;
    role = "server";
    package = pkgs.k3s_1_35;
    extraFlags = toString ([
      "--disable traefik" # we run our own Traefik via Helm (argocd-apps/traefik.yaml)
      # servicelb (klipper) stays enabled: single-node LB, Traefik binds the host IP directly
      "--write-kubeconfig-mode=644"
      "--write-kubeconfig-group=k3s"
      "--prefer-bundled-bin"
      "--default-local-storage-path ${config.homelab.k3s.storagePath}"
      # all settings live in kubeletConfig and are passed via --config.
      "--kubelet-arg=config=${kubeletConfig}"
    ] ++ map (san: "--tls-san ${san}") config.homelab.k3s.tlsSans);
    containerdConfigTemplate = ''
      {{ template "base" . }}
      [plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.nvidia]
        runtime_type = "io.containerd.runc.v2"
      [plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.nvidia.options]
        BinaryName = "${pkgs.nvidia-container-toolkit.tools}/bin/nvidia-container-runtime.cdi"
    '';
  };

  # ensure containerd config dir exists before tmpfiles creates the template symlink
  systemd.tmpfiles.rules = [
    "d /var/lib/rancher/k3s/agent/etc/containerd 0755 root root -"
  ];

  users.groups.k3s = { };

  environment.sessionVariables = {
    KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
  };

  networking.firewall.allowedTCPPorts = [
    6443 # k3s apiserver
    80    # Traefik ingress (klipper binds these on the node)
    443
    2222  # Forgejo git-SSH (host sshd owns 22)
  ];
  networking.firewall.allowedUDPPorts = [ 8472 ];
  networking.firewall.checkReversePath = "loose";
  networking.firewall.trustedInterfaces = [
    "cni0"
    "flannel.1"
  ];
  };
}
