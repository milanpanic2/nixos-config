{ ... }:

# AMD GPU host (paxos). amdgpu + mesa autodetect everything on Wayland, so there
# is almost nothing to set — unlike the NVIDIA host, no DRM-device pin and no
# Vulkan-ICD restriction are needed (a single native RADV device, no multi-ICD
# race). VA-API decode uses the radeonsi driver; pinning it is optional (libva
# autodetects) but documents intent and mirrors the NVIDIA host's explicit
# LIBVA_DRIVER_NAME. This var merges with modules/desktop.nix's generic ones.
{
  environment.sessionVariables.LIBVA_DRIVER_NAME = "radeonsi";
}
