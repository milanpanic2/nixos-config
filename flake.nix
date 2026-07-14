{
  description = "NixOS homelab (nixos: RTX 3090, Sunshine NVFBC, K3s) + hometown Moonlight client (paxos)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }:
    let
      # Defaults applied to every host — the one place to change them. Each host's
      # configuration.nix imports only its own flavour of modules on top of this.
      shared = { lib, ... }: {
        nix.settings.experimental-features = [ "nix-command" "flakes" ];
        nixpkgs.config.allowUnfree = true;
        hardware.enableAllFirmware = true;

        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;

        networking.networkmanager.enable = true;
        i18n.defaultLocale = "en_US.UTF-8";

        # Per-machine state anchor (NOT the running release). mkDefault so any
        # single host can override it with a plain assignment.
        system.stateVersion = lib.mkDefault "26.05";
      };

      # Build a host: its own module set + the shared defaults + home-manager.
      mkHost = { module, user, home }: nixpkgs.lib.nixosSystem {
        modules = [
          shared
          module
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # Move pre-existing dotfiles aside instead of hard-failing the rebuild.
            home-manager.backupFileExtension = "hm-bak";
            home-manager.users.${user} = import home;
          }
        ];
      };
    in
    {
      nixosConfigurations = {
        nixos = mkHost {
          module = ./hosts/nixos/configuration.nix;
          user = "mpanic";
          home = ./hosts/nixos/home.nix;
        };

        paxos = mkHost {
          module = ./hosts/paxos/configuration.nix;
          user = "mpanic2";
          home = ./hosts/paxos/home.nix;
        };
      };
    };
}
