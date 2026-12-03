# Set the shared system defaults for both laptops.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Boot and kernel.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.plymouth.enable = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  system.nixos.label = config.system.nixos.release;

  # Intel hardware and laptop power.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver ];
  };
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = lib.mkDefault (!config.services.tuned.enable);

  # Limit swapping during local AI workloads.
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

  # Nix cache and garbage collection.
  nix.settings = import ./nix-settings.nix;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  systemd.services.nix-gc.serviceConfig.ExecStartPre =
    "${lib.getExe' config.nix.package "nix-env"} --profile /nix/var/nix/profiles/system --delete-generations +15";

  networking.networkmanager.enable = true;

  # Audio and Bluetooth headset support.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # App compatibility and containers.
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

  # Locale, shell, and session defaults.
  time.timeZone = lib.mkDefault "Europe/Kyiv";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;
  xdg.terminal-exec.enable = true;
  environment.sessionVariables.PATH = [ "$HOME/.local/share/mise/shims" ];
  environment.variables = {
    EDITOR = "micro";
    SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/rbw/ssh-agent-socket";
  };

  # Expose the rbw agent to systemd user services.
  environment.etc."environment.d/60-rbw.conf".text = ''
    SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/rbw/ssh-agent-socket
  '';

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.iosevka
  ];

  environment.systemPackages = with pkgs; [
    # Build and packaging tools.
    autoconf
    automake
    binutils
    bison
    debugedit
    fakeroot
    flex
    gcc
    gettext
    gnumake
    groff
    libtool
    m4
    pkg-config

    # Shell and development tools.
    curl
    file
    fzf
    git
    just
    micro
    mise
    nano
    python3

    # Containers, hardware diagnostics, and desktop utilities.
    distrobox
    intel-gpu-tools
    libva-utils
    pavucontrol
    pinentry-qt
    rbw
  ];
}
