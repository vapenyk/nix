# Configure the Vivobook for Intel Xe, gaming, and virtual machines.
{
  nixos =
    { pkgs, ... }:
    {
      imports = [
        ./hardware-configuration.nix
        ../../modules/ai.nix
        ../../modules/desktop.nix
        ../../modules/desktop-apps.nix
        ../../modules/gaming.nix
        ../../modules/virtualization.nix
      ];

      # Select Xe for the integrated GPU.
      boot.kernelParams = [
        "i915.force_probe=!7d55"
        "xe.force_probe=7d55"
      ];
      # Bring up the display before Plymouth exits.
      boot.initrd.kernelModules = [ "xe" ];

      hardware.cpu.intel.npu.enable = true;
      services.intel-lpmd.enable = true;

      hardware.graphics.extraPackages = with pkgs; [
        intel-compute-runtime
        vpl-gpu-rt
      ];
      environment.systemPackages = [ pkgs.libvpl ];
    };
}
