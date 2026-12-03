# Set up the Umbriel session, greeter, and desktop integration.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cursorTheme = "Bibata-Modern-Classic";
  cursorSize = 24;
in
{
  imports = [
    inputs.noctalia.nixosModules.default
    inputs.umbriel.nixosModules.default
    inputs.luciole.nixosModules.default
  ];

  # Start the desktop shell with Umbriel.
  programs.noctalia = {
    enable = true;
    systemd.enable = true;
  };
  programs.umbriel.enable = true;
  programs.luciole.enable = true;
  services.gvfs.enable = true;
  services.oo7.enable = true;

  services.displayManager.noctalia-greeter = {
    enable = true;
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = cursorTheme;
    };
    settings.cursor.size = cursorSize;
    settings.session.default = "Umbriel";
  };

  # Share appearance defaults across desktop apps.
  environment.systemPackages = [ pkgs.bibata-cursors ];
  xdg.icons.fallbackCursorThemes = [ cursorTheme ];

  environment.sessionVariables = {
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_QPA_PLATFORMTHEME = "xdgdesktopportal";
    XCURSOR_THEME = cursorTheme;
    XCURSOR_SIZE = toString cursorSize;
  };

  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          cursor-theme = cursorTheme;
          cursor-size = lib.gvariant.mkInt32 cursorSize;
        };
      }
    ];
  };

  # Route file dialogs and secrets to the session backends.
  xdg.mime.defaultApplications."inode/directory" = [ "dev.noctalia.luciole.desktop" ];
  xdg.portal.extraPortals = [ config.programs.luciole.package ];
  xdg.portal.config.umbriel = {
    default = [
      "umbriel"
      "gtk"
    ];
    "org.freedesktop.impl.portal.FileChooser" = [
      "luciole"
      "gtk"
    ];
    "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
  };

  # Prepare user directories and mount removable drives.
  systemd.user.services.udiskie = {
    description = "Automatically mount removable drives";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    path = [ pkgs.xdg-utils ];
    serviceConfig.ExecStart = "${pkgs.udiskie}/bin/udiskie --automount --notify --no-tray";
  };

  systemd.user.services.xdg-user-dirs = {
    description = "Update XDG user directories";
    wantedBy = [ "graphical-session-pre.target" ];
    before = [ "graphical-session-pre.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.xdg-user-dirs}/bin/xdg-user-dirs-update";
    };
  };
}
