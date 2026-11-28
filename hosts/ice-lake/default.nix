{ ... }:
{
  imports = [ ./hardware-configuration.nix ./local.nix ];

  networking.hostName = "ice-lake";
}
