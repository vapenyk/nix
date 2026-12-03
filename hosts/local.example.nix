# Template for the installer account and machine-local overrides.
{
  # The ignored local.nix is copied to the world-readable /nix/store. Keep secrets outside this repository.
  username = "YOUR_USERNAME";
  homeDirectory = "/home/YOUR_USERNAME";
  uid = 1000;
  stateVersion = "26.05"; # Use the installed system's value.

  # Add machine-local NixOS options inside this module if needed.
  nixos = { };
}
