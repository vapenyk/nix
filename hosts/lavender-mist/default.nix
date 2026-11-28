{ ... }:
{
  imports = [ ./hardware-configuration.nix ];

  nix.settings = {
    max-jobs = 1;
    cores = 4;
  };
}
