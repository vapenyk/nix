{
  description = "Noctalia on two Intel laptops";

  inputs = {
    nixpkgs.url = "tarball+https://releases.nixos.org/nixos/unstable/nixos-26.11pre1125864.2786a2a72088/nixexprs.tar.zst";
    noctalia.url = "github:noctalia-dev/noctalia/17e51bdbcd13da9f57858fbb30f19b7d723e629c";
    umbriel.url = "github:noctalia-dev/umbriel/13d97a28a26e3a077a032319c5183e48c55bc9cb";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter/ec778fcba85ea07e94213939d11baabcd009817d";
    luciole.url = "github:noctalia-dev/luciole/c91150b41dab0eac403800e8d005946d8f1fd68c";
    xdg-desktop-portal-umbriel.url = "github:noctalia-dev/xdg-desktop-portal-umbriel/da68a4376cd69595ac2fe439ec8c773e3bed0204";
    umbriel.inputs.xdg-desktop-portal-umbriel.follows = "xdg-desktop-portal-umbriel";
  };

  outputs = inputs@{ nixpkgs, ... }:
    let
      mkLaptop = host: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./modules/base.nix
          ./modules/desktop.nix
          (./hosts + "/${host}/default.nix")
        ];
      };
    in {
      nixosConfigurations = {
        lavender = mkLaptop "lavender";
        ice-lake = mkLaptop "ice-lake";
      };
    };
}
