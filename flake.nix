{
  description = "Noctalia on two Intel laptops";

  inputs = {
    nixpkgs.url = "tarball+https://releases.nixos.org/nixos/unstable/nixos-26.11pre1125864.2786a2a72088/nixexprs.tar.zst";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    noctalia.url = "github:noctalia-dev/noctalia/17e51bdbcd13da9f57858fbb30f19b7d723e629c";
    umbriel.url = "github:noctalia-dev/umbriel/13d97a28a26e3a077a032319c5183e48c55bc9cb";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter/ec778fcba85ea07e94213939d11baabcd009817d";
    luciole.url = "github:noctalia-dev/luciole/c91150b41dab0eac403800e8d005946d8f1fd68c";
    xdg-desktop-portal-umbriel.url = "github:noctalia-dev/xdg-desktop-portal-umbriel/da68a4376cd69595ac2fe439ec8c773e3bed0204";
    umbriel.inputs.xdg-desktop-portal-umbriel.follows = "xdg-desktop-portal-umbriel";
  };

  outputs = inputs@{ nixpkgs, ... }:
    let
      hosts = [ "lavender-mist" "lavender" ];
      hostDirectory = host: ./hosts + "/${host}";
      localFile = host: hostDirectory host + "/local.nix";
      mkHome = host:
        let local = import (localFile host);
        in inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          modules = [
            ./home.nix
            {
              home.username = local.username;
              home.homeDirectory = local.homeDirectory;
            }
          ];
        };
      mkLaptop = host: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./modules/base.nix
          ./modules/desktop.nix
          (hostDirectory host + "/default.nix")
          ({ ... }:
            let local = import (localFile host);
            in {
              imports = [ (local.nixos or {}) ];
              networking.hostName = host;
              system.stateVersion = local.stateVersion;
              users.users.${local.username} = {
                isNormalUser = true;
                home = local.homeDirectory;
                extraGroups = [ "wheel" "networkmanager" ];
              } // nixpkgs.lib.optionalAttrs (local ? uid) { inherit (local) uid; };
            })
        ];
      };
    in {
      nixosConfigurations = nixpkgs.lib.genAttrs hosts mkLaptop;
      homeConfigurations = nixpkgs.lib.genAttrs
        (builtins.filter (host: builtins.pathExists (localFile host)) hosts)
        mkHome;
    };
}
