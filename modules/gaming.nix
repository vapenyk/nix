# Install Steam, Gamescope, and the performance overlay.
{ lib, pkgs, ... }:

{
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steam"
      "steam-unwrapped"
    ];
  programs.steam = {
    enable = true;
    extraPackages = with pkgs; [
      gamescope
      mangohud
    ];
  };
  programs.gamescope.enable = true;
  environment.systemPackages = [ pkgs.mangohud ];
}
