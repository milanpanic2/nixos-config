{ ... }:

# AMD GPU host (paxos). amdgpu + mesa autodetect everything on Wayland.
{
  environment.sessionVariables.LIBVA_DRIVER_NAME = "radeonsi";
}
