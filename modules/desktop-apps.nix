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
