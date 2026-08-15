{ config, pkgs, ... }:

{
  services.xserver.videoDrivers = [ "nvidia" ];
  
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    powerManagement.enable = false;
    nvidiaSettings = false;
  };

  hardware.nvidia-container-toolkit = {
    enable = true;
    device-name-strategy = "uuid";
  };

  boot.blacklistedKernelModules = [ "nouveau" ];

  # VA-API GPU video decode via nvidia-vaapi-driver. Set at the session level
  # because the SDDM-launched XFCE session doesn't source home-manager's vars
  # (same reason modules/display-5k.nix exports XCURSOR_SIZE here).
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct"; # required for nvidia-vaapi-driver 0.0.11+
    MOZ_DISABLE_RDD_SANDBOX = "1"; # let Firefox's sandboxed decoder reach the driver
  };

  environment.systemPackages = with pkgs; [
    cudaPackages.cudatoolkit
  ];

  # CUDA binary cache (flakes are enabled globally in flake.nix).
  nix.settings = {
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
  };
}
