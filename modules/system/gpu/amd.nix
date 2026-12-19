{ pkgs, ... }:

# AMD GPU host (paxos). amdgpu + mesa autodetect everything on Wayland.
{
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "radeonsi";
    MOZ_DISABLE_RDD_SANDBOX = "1";
  };

  environment.systemPackages = with pkgs; [ nvtopPackages.amd amdgpu_top libva-utils ];
}
