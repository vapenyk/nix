{ pkgs, ... }:

{
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  services.udiskie = {
    enable = true;
    tray = "never";
  };

  services.flatpak = {
    enable = true;
    packages = [
      "app.zen_browser.zen"
      "com.github.tchx84.Flatseal"
      "dev.vencord.Vesktop"
      "io.github.flattool.Warehouse"
      "io.github.kolunmi.Bazaar"
      "it.mijorus.gearlever"
      "org.telegram.desktop"
    ];
  };

  home.packages = with pkgs; [
    nodejs
    bun
    opencode
    codex
    gh
    nil
    nixd
  ];
}
