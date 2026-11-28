{ config, inputs, pkgs, ... }:
{
  imports = [
    inputs.noctalia.nixosModules.default
    inputs.umbriel.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
    inputs.luciole.nixosModules.default
  ];

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
  };
  programs.umbriel.enable = true;
  programs.luciole.enable = true;
  services.oo7.enable = true;

  environment.etc."xdg/umbriel/config.toml".source = ../config/umbriel.toml;

  systemd.user.services.xdg-user-dirs = {
    description = "Update XDG user directories";
    wantedBy = [ "graphical-session-pre.target" ];
    before = [ "graphical-session-pre.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.xdg-user-dirs}/bin/xdg-user-dirs-update";
    };
  };

  xdg.mime.defaultApplications."inode/directory" = [ "dev.noctalia.luciole.desktop" ];
  xdg.portal.extraPortals = [ config.programs.luciole.package ];
  xdg.portal.config.umbriel = {
    default = [ "umbriel" "gtk" ];
    "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
    "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings.session.default = "Umbriel";
  };
}
