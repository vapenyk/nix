{
  home.umbrielDisplays = false;

  nixos = {
    imports = [
      ./hardware-configuration.nix
      ../../modules/desktop.nix
    ];

    nix.settings = {
      max-jobs = 1;
      cores = 4;
    };
  };
}
