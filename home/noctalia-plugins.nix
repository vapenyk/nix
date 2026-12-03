# Configure Noctalia plugins for both laptops.
let
  plugins = [ "prponkshe/umbriel-displays" ];
in
{
  xdg.configFile."noctalia/plugins-nix.toml".text = ''
    [plugins]
    enabled = ${builtins.toJSON plugins}

    [[plugins.source]]
    name = "official"
    kind = "git"
    location = "https://github.com/noctalia-dev/official-plugins"
    enabled = true

    [[plugins.source]]
    name = "community"
    kind = "git"
    location = "https://github.com/noctalia-dev/community-plugins"
    enabled = true
  '';
}
