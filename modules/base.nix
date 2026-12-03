{
  config,
  lib,
  pkgs,
  ...
}:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.settings = import ./nix-settings.nix;

  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = lib.mkDefault (!config.services.tuned.enable);

  time.timeZone = lib.mkDefault "Europe/Kyiv";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
  programs.zsh.enable = true;
  programs.zsh.interactiveShellInit = ''
    eval "$(mise activate zsh)"
    source <(${lib.getExe pkgs.fzf} --zsh)
  '';
  programs.starship.enable = true;
  users.defaultUserShell = pkgs.zsh;
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver ];
  };
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    memoryMax = 8 * 1024 * 1024 * 1024;
    algorithm = "lzo-rle";
    priority = 100;
  };
  boot.kernelParams = [ "zswap.enabled=0" ];
  boot.kernel.sysctl = {
    "vm.swappiness" = 1;
    "vm.page-cluster" = 0;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.flatpak.enable = true;
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    alsa-lib
    libx11
    libxext
    libglvnd
    libpulseaudio
    stdenv.cc.cc.lib
  ];
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
  virtualisation.podman.enable = true;
  xdg.terminal-exec.enable = true;

  environment.sessionVariables.PATH = [ "$HOME/.local/share/mise/shims" ];

  environment.variables = {
    EDITOR = "micro";
    SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/rbw/ssh-agent-socket";
  };

  environment.etc."environment.d/60-rbw.conf".text = ''
    SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/rbw/ssh-agent-socket
  '';

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.iosevka
  ];

  environment.systemPackages = with pkgs; [
    autoconf
    automake
    bat
    binutils
    bison
    btop
    curl
    debugedit
    distrobox
    fakeroot
    fastfetch
    file
    firefox
    flex
    fzf
    gcc
    gettext
    git
    gnumake
    groff
    imv
    intel-gpu-tools
    jq
    just
    kitty
    libtool
    libva-utils
    m4
    micro
    mise
    mpv
    nano
    pavucontrol
    pinentry-qt
    pkg-config
    python3
    rbw
    ripgrep
    wl-clipboard
    zed-editor
    (chromium.override {
      commandLineArgs = lib.concatStringsSep " " [
        "--ozone-platform=wayland"
        "--enable-gpu-rasterization"
        "--enable-zero-copy"
        "--ignore-gpu-blocklist"
        "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,AcceleratedVideoEncoder,WaylandWindowDecorations"
      ];
    })
  ];
}
