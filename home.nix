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
    bat
    btop
    fastfetch
    handy
    nil
    nixd
    starship
    telegram-desktop
    vesktop
    caligula
    zed-editor
    (chromium.override {
      commandLineArgs = pkgs.lib.concatStringsSep " " [
        "--ozone-platform=wayland"
        "--enable-gpu-rasterization"
        "--enable-zero-copy"
        "--ignore-gpu-blocklist"
        "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,AcceleratedVideoEncoder,WaylandWindowDecorations"
      ];
    })
  ];
}
