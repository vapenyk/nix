# Register the Noctalia display plugin on supported hosts.
{
  config,
  inputs,
  lib,
  ...
}:

{
  options.umbrielDisplays = lib.mkEnableOption "the Umbriel Displays panel in Noctalia";

  config.xdg.configFile."noctalia/plugins-nix.toml" = lib.mkIf config.umbrielDisplays {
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
      location = "${inputs.noctalia-community-plugins}"
      enabled = true
    '';
  };
}
