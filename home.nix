{ pkgs, ... }:

{
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    nodejs
    bun
    opencode
    codex
    gh
  ];
}
