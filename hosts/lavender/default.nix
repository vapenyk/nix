{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ./local.nix ];

  networking.hostName = "lavender";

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
