{ pkgs, ... }:

{
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  services.flatpak = {
    enable = true;
    update.auto.enable = true;
    overrides.settings.global.Environment.XCURSOR_PATH = "/run/host/user-share/icons:/run/host/share/icons";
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
    telegram-desktop
    vesktop
    caligula
  ];
}
