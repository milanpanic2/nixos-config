{
  description = "NixOS homelab: RTX 3090, X11+Openbox, Sunshine NVFBC streaming, K3s cluster";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # Move pre-existing dotfiles aside instead of hard-failing the whole
          # rebuild when an app already generated the file (e.g. tint2rc).
          home-manager.backupFileExtension = "hm-bak";
          home-manager.users.mpanic = import ./home.nix;
        }
      ];
    };
  };
}
