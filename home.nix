{ lib, pkgs, umbrielDisplaysSource ? null, ... }:

{
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  xdg.configFile."noctalia/plugins-nix.toml" = lib.mkIf (umbrielDisplaysSource != null) {
    text = ''
      [plugins]
      enabled = ["prponkshe/umbriel-displays"]

      [[plugins.source]]
      name = "official"
      kind = "git"
      location = "https://github.com/noctalia-dev/official-plugins"
      enabled = true

      [[plugins.source]]
      name = "community"
      kind = "path"
      location = "${umbrielDisplaysSource}"
      enabled = true
    '';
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
