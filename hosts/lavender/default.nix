{ ... }:
{
  imports = [ ./hardware-configuration.nix ./local.nix ];

  networking.hostName = "lavender";
}
