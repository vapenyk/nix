# Build NixOS and Home Manager profiles for both laptops.
{
  description = "Noctalia on two Intel laptops";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-flatpak.url = "github:gmodena/nix-flatpak/latest";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    luciole.url = "github:noctalia-dev/luciole/cachix";
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      hosts = [
        "lavender-mist"
        "lavender"
      ];
      hostDirectory = host: ./hosts + "/${host}";
      localFile = host: hostDirectory host + "/local.nix";
      hostConfig = host: import (hostDirectory host + "/default.nix");

      # Build a standalone home activation for the local account.
      mkHome =
        host:
        let
          local = import (localFile host);
        in
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs; };
          modules = [
            inputs.nix-flatpak.homeManagerModules.nix-flatpak
            ./home.nix
            ./modules/home/umbriel-displays.nix
            (hostConfig host).home
            {
              home.username = local.username;
              home.homeDirectory = local.homeDirectory;
            }
          ];
        };

      # Combine the system base with the selected host.
      mkLaptop =
        host:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./modules/base.nix
            (hostConfig host).nixos
            (
              { ... }:
              let
                local = import (localFile host);
              in
              {
                imports = [ (local.nixos or { }) ];
                networking.hostName = host;
                system.stateVersion = local.stateVersion;
                users.users.${local.username} = {
                  isNormalUser = true;
                  home = local.homeDirectory;
                  extraGroups = [
                    "wheel"
                    "networkmanager"
                  ];
                }
                // nixpkgs.lib.optionalAttrs (local ? uid) { inherit (local) uid; };
              }
            )
          ];
        };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
      nixosConfigurations = nixpkgs.lib.genAttrs hosts mkLaptop;
      homeConfigurations = nixpkgs.lib.genAttrs (builtins.filter (
        host: builtins.pathExists (localFile host)
      ) hosts) mkHome;
    };
}
