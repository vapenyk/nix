{
  description = "Noctalia on two Intel laptops";

  nixConfig = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  inputs = {
    nixpkgs.url = "tarball+https://releases.nixos.org/nixos/unstable/nixos-26.11pre1125864.2786a2a72088/nixexprs.tar.zst";
    home-manager.url = "github:nix-community/home-manager";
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
      mkHome =
        host:
        let
          local = import (localFile host);
        in
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs.umbrielDisplaysSource =
            if local.umbrielDisplays or false then inputs.noctalia-community-plugins else null;
          modules = [
            inputs.nix-flatpak.homeManagerModules.nix-flatpak
            ./home.nix
            {
              home.username = local.username;
              home.homeDirectory = local.homeDirectory;
            }
          ];
        };
      mkLaptop =
        host:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./modules/base.nix
            ./modules/desktop.nix
            (hostDirectory host + "/default.nix")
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
      nixosConfigurations = nixpkgs.lib.genAttrs hosts mkLaptop;
      homeConfigurations = nixpkgs.lib.genAttrs (builtins.filter (
        host: builtins.pathExists (localFile host)
      ) hosts) mkHome;
    };
}
