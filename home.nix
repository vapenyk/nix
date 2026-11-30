{ pkgs, ... }:

{
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  services.flatpak = {
    enable = true;
    update.auto.enable = true;
    packages = [
      "com.github.tchx84.Flatseal"
      "io.github.flattool.Warehouse"
      "io.github.kolunmi.Bazaar"
      "it.mijorus.gearlever"
      "com.ranfdev.DistroShelf"
    ];
  };

  home.packages = with pkgs; [
    nodejs
    bun
    opencode
    codex
    gh
    handy
    nil
    nixd
    pinentry-qt
    telegram-desktop
    vesktop
    caligula
  ];
}
