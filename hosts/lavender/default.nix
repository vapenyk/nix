{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  boot.kernelParams = [
    "i915.force_probe=!7d55"
    "xe.force_probe=7d55"
  ];

  hardware.cpu.intel.npu.enable = true;
  services.intel-lpmd.enable = true;
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    environmentVariables = {
      OLLAMA_VULKAN = "1";
      OLLAMA_IGPU_ENABLE = "1";
      OLLAMA_CONTEXT_LENGTH = "32560";
    };
  };

  hardware.graphics.extraPackages = with pkgs; [
    intel-compute-runtime
    vpl-gpu-rt
  ];
  environment.systemPackages = with pkgs; [
    libvpl
  ];
}
