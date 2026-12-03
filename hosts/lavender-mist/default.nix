# Configure the older Intel laptop with lower build parallelism.
{
  nixos = {
    imports = [
      ./hardware-configuration.nix
      ../../modules/ai.nix
      ../../modules/desktop.nix
      ../../modules/desktop-apps.nix
    ];

    # Limit concurrent builds on the older CPU.
    nix.settings = {
      max-jobs = 1;
      cores = 4;
    };
  };

  # Keep the display plugin disabled on this laptop.
  home.umbrielDisplays = false;
}
