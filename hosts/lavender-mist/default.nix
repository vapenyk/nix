{
  home.umbrielDisplays = false;

  nixos = {
    imports = [
      ./hardware-configuration.nix
      ../../modules/ai.nix
      ../../modules/desktop.nix
      ../../modules/desktop-apps.nix
    ];

    nix.settings = {
      max-jobs = 1;
      cores = 4;
    };
  };
}
