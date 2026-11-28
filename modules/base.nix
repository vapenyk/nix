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

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.extra-substituters = [ "https://noctalia.cachix.org" ];
  nix.settings.extra-trusted-public-keys = [
    "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
  ];

  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = lib.mkDefault (!config.services.tuned.enable);

  time.timeZone = lib.mkDefault "Europe/Kyiv";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
  programs.zsh.enable = true;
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
    memoryPercent = 100;
    algorithm = "zstd";
    priority = 100;
  };
  boot.kernelParams = [ "zswap.enabled=0" ];
  boot.kernel.sysctl = {
    "vm.swappiness" = 150;
    "vm.page-cluster" = 0;
    "vm.vfs_cache_pressure" = 50;
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.flatpak.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
  virtualisation.podman.enable = true;
  xdg.terminal-exec.enable = true;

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
    bat
    btop
    curl
    distrobox
    fastfetch
    firefox
    fzf
    git
    imv
    intel-gpu-tools
    jq
    just
    kitty
    (runCommand "adwaita-cursors" { } ''
      theme="$out/share/icons/Adwaita"
      mkdir -p "$theme"
      cp -r ${adwaita-icon-theme}/share/icons/Adwaita/cursors "$theme/"
    '')
    libva-utils
    micro
    mpv
    nano
    pavucontrol
    pinentry-curses
    python3
    rbw
    ripgrep
    thermald
    wl-clipboard
    zed-editor
    (chromium.overrideAttrs (old: {
      buildCommand = old.buildCommand + ''
        wrapProgram "$out/bin/chromium" \
          --run '
            flags_file="''${XDG_CONFIG_HOME:-$HOME/.config}/chromium-flags.conf"
            chromium_flags=()
            if [[ -r "$flags_file" ]]; then
              while IFS= read -r flag || [[ -n "$flag" ]]; do
                [[ "$flag" == --* ]] && chromium_flags+=("$flag")
              done < "$flags_file"
            fi
          ' \
          --add-flags '"''${chromium_flags[@]}"'
      '';
    }))
  ];
}
