{ ... }:
{
  # Keep the username and stateVersion from the installed system.
  users.users.YOUR_USERNAME = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };

  # Replace this with the exact value from /etc/nixos/configuration.nix.
  system.stateVersion = "26.05";
}
