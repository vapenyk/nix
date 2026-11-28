{
  username = "YOUR_USERNAME";
  homeDirectory = "/home/YOUR_USERNAME";
  uid = 1000;
  stateVersion = "26.05"; # Use the installed system's value.
  umbrielDisplays = false; # Enable the Noctalia display panel with `just home`.

  # Add machine-local NixOS options inside this module if needed.
  nixos = { };
}
