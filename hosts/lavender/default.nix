{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  hardware.cpu.intel.npu.enable = true;
  services.intel-lpmd.enable = true;
  hardware.graphics.extraPackages = with pkgs; [
    intel-compute-runtime
    vpl-gpu-rt
  ];
  environment.systemPackages = with pkgs; [
    libvpl
  ];
}
