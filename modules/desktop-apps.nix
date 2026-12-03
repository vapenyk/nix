# Install the everyday apps and tools for both desktops.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    firefox
    imv
    jq
    kitty
    mpv
    ripgrep
    wl-clipboard
  ];
}
