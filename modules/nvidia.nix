{ ... }:
{
  services.xserver.videoDrivers = [ "nvidia" ];

  boot.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_drm" ];

  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    powerManagement.enable = true;
    prime = {
      nvidiaBusId = "PCI:1@0:0:0";
      amdgpuBusId = "PCI:8@0:0:0";
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    };
  };
}
