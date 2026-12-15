{ config, pkgs, ... }:

# NVIDIA GPU host: driver, power cap, VA-API decode, and the KWin/Vulkan pins
# that keep Plasma + Firefox stable on NVIDIA + Wayland.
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

  # Stable /dev/dri/nvidia-card symlink for the GPU the display is wired to, so
  # KWIN_DRM_DEVICES can point at it by a fixed name (kernel card numbering isn't
  # stable across boots). 0000:01:00.0 is the TOP PCIe x16 slot, which now holds
  # the RTX 4070 (display card). The RTX 3090 lives in the second slot and is
  # compute-only (Kubernetes), so it must NOT be the display card. If after a
  # card swap the top slot isn't 01:00.0, run `nvidia-smi --query-gpu=name,pci.bus_id
  # --format=csv` and update this address to the 4070's bus id.
  services.udev.extraRules = ''
    KERNEL=="card*", KERNELS=="0000:01:00.0", SUBSYSTEM=="drm" SYMLINK+="dri/nvidia-card"
  '';

  # Cap ONLY the RTX 3090 (compute/cluster card) to 260 W (range 100–365) to keep
  # temps in the high-70s under load. The 4070 (display card) is left at its stock
  # cap, which is well below 260 W. We select the 3090 by its UUID (-i), which is
  # burned into the card and does NOT change when it moves between PCIe slots or
  # the driver renumbers devices — unlike the PCI bus id or index. Get it with
  # `nvidia-smi --query-gpu=name,uuid --format=csv` if the card is ever replaced.
  # Timer re-applies it: the limit resets to default on driver reload or when the
  # GPU loses all clients. Raise the number for more headroom.
  systemd.services.nvidia-power-limit = {
    description = "Cap the RTX 3090 power limit to 260 W";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${config.hardware.nvidia.package.bin}/bin/nvidia-smi -i GPU-b5f155dd-ba4c-e794-5c6e-a34ebda636b1 --power-limit=260";
    };
  };

  systemd.timers.nvidia-power-limit = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "30s";
      OnUnitActiveSec = "2min";
    };
  };

  environment.sessionVariables = {
    # VA-API GPU video decode via nvidia-vaapi-driver.
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct"; # required for nvidia-vaapi-driver 0.0.11+
    MOZ_DISABLE_RDD_SANDBOX = "1"; # let Firefox's sandboxed decoder reach the driver

    # Force linear (no-modifier) dmabufs out of Firefox. NVIDIA exports
    # VAAPI-decoded frames with format modifiers KWin can't import — KWin rejects
    # the buffer ("zwp_linux_buffer_params_v1 error 7: importing the supplied
    # dmabufs failed") and the whole Firefox process SIGSEGVs the moment hardware
    # video decode produces its first frame (seen alongside "NVRM: VM: invalid
    # mmap context" in dmesg). Dropping modifier negotiation makes NVIDIA<->KWin
    # dmabuf sharing reliable while keeping GPU decode + WebRender on. If Firefox
    # STILL crashes on video after this, the fallback is to disable VAAPI decode
    # (media.ffmpeg.vaapi.enabled=false in home.nix) and accept CPU video decode.
    MOZ_DISABLE_DMABUF_MODIFIERS = "1";

    # Pin KWin's primary render device to the NVIDIA GPU (the GPU the display is
    # wired to, via the nvidia-card symlink above). KWin otherwise defaults to the
    # iGPU and rejects NVIDIA-decoded video dmabufs, which SIGSEGVs Firefox the
    # moment hardware video decode starts (e.g. playing a YouTube video).
    KWIN_DRM_DEVICES = "/dev/dri/nvidia-card";

    # Expose ONLY the NVIDIA Vulkan ICD to the session. KWin 6.7's new
    # GpuManager/VulkanDevice layer leans on the Vulkan loader, which probes
    # *every* ICD mesa ships — including radeon_icd (RADV) — even though the iGPU
    # is disabled in BIOS and amdgpu never binds. The loader still dlopens
    # libvulkan_radeon.so, finds no device, and unloads it; that load/unload races
    # a queue-submit thread still inside the library and SIGSEGVs KWin in
    # VulkanDevice::~VulkanDevice() -> GpuManager, sending kwin_wayland into a
    # ~1/sec crash loop at session start (that's the "dead mouse for 15s" — no
    # compositor until a restart finally wins the race). Disabling the iGPU in
    # BIOS doesn't help because the crash is in probing the ICD *library*, not in
    # using the GPU. Pinning the loader to the single NVIDIA ICD means RADV is
    # never dlopened, so the race can't happen. Known KWin 6.7 multi-ICD
    # regression; the box renders + games entirely on NVIDIA, so nothing is lost.
    VK_DRIVER_FILES = "/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json";
  };

  # Same pin for the SDDM greeter's own kwin_wayland — it runs as the sddm user
  # and doesn't source the session vars above, so without this it can hit the
  # same multi-ICD Vulkan crash before the user session takes over.
  systemd.services.display-manager.environment.VK_DRIVER_FILES =
    "/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json";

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
