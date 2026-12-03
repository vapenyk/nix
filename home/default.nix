# Configure the laptop user's Home Manager profile.
{ pkgs, ... }:

{
  imports = [ ./noctalia-plugins.nix ];

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  services.flatpak = {
    enable = true;
    update.auto.enable = true;
    # Make host cursor themes visible inside Flatpaks.
    overrides.settings.global.Environment.XCURSOR_PATH =
      "/run/host/user-share/icons:/run/host/share/icons";
    packages = [
      "com.github.tchx84.Flatseal"
      "io.github.flattool.Warehouse"
      "io.github.kolunmi.Bazaar"
      "it.mijorus.gearlever"
      "com.ranfdev.DistroShelf"
    ];
  };

  home.packages = with pkgs; [
    # Terminal and development tools.
    bat
    btop
    fastfetch
    nil
    nixd
    starship
    zed-editor

    # Desktop apps.
    caligula
    handy
    telegram-desktop
    vesktop

    # Enable native Wayland and hardware video acceleration.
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
