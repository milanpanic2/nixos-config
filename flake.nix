{
  description = "NixOS configurations for nixos and paxos";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.05";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-stable, home-manager, ... }: {
    nixosConfigurations = {

      nixos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit nixpkgs-stable; };
        modules = [
          ./hosts/nixos
          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.mpanic = import ./hosts/nixos/home.nix;
          }
        ];
      };

      paxos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit nixpkgs-stable; };
        modules = [
          ./hosts/paxos
          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.mpanic2 = import ./hosts/paxos/home.nix;
          }
        ];
      };

    };
  };
}
