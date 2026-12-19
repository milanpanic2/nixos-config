{
  description = "NixOS homelab (nixos: RTX 3090, Sunshine KMS on Plasma/Wayland, K3s) + hometown Moonlight client (paxos)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Kernel-only snapshot, pinned independently of the main nixpkg
    # Only consumed by boot.kernelPackages on the nixos host;
    # bump the rev to get newer patches.
    nixpkgs-kernel.url = "github:NixOS/nixpkgs/0bb2eedc20e4739f29e8045034f2828ad7054f8f";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative KDE Plasma config (panels, fonts, cursor, shortcuts) so the
    # desktop is reproducible from the flake instead of hand-tweaked in the GUI.
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Fresh — a non-modal terminal editor (Rust).
    fresh.url = "github:sinelaw/fresh";
  };

  outputs = { self, nixpkgs, nixpkgs-kernel, home-manager, plasma-manager, fresh, nur, ... }:
    let
      # Defaults applied to every host — the one place to change them. Each host's
      # configuration.nix imports only its own flavour of modules on top of this.
      shared = { config, lib, ... }: {
        nix.settings.experimental-features = [ "nix-command" "flakes" ];
        nixpkgs.config.allowUnfree = true;
        hardware.enableAllFirmware = true;

        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;
        # Cap boot entries so old generations don't fill the 1G /boot ESP.
        boot.loader.systemd-boot.configurationLimit = 10;

        # NixOS keeps every build generation (and all their store paths) forever
        # Retention is by COUNT: keep the latest 10 generations no matter how old,
        # then collect the freed store paths.
        # nix-collect-garbage can only prune by age, so the count prune is done
        # with `nix-env --delete-generations +N` in a weekly unit of our own.
        systemd.services.nix-prune-generations = {
          description = "Keep only the latest 10 NixOS generations, then GC";
          startAt = "weekly";
          serviceConfig.Type = "oneshot";
          path = [ config.nix.package ];
          script = ''
            nix-env -p /nix/var/nix/profiles/system --delete-generations +10
            nix-collect-garbage
          '';
        };
        nix.optimise.automatic = true; # hardlink-dedup identical store files.

        # Cap journald so system/service logs can't grow unbounded.
        services.journald.extraConfig = "SystemMaxUse=1G";

        networking.networkmanager.enable = true;
        i18n.defaultLocale = "en_US.UTF-8";

        # Per-machine state anchor (NOT the running release). mkDefault so any
        # single host can override it with a plain assignment.
        system.stateVersion = lib.mkDefault "26.05";
      };

      # Build a host: its own module set + the shared defaults + home-manager.
      mkHost = { module, user, home, extraSpecialArgs ? {} }: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit nixpkgs-kernel; } // extraSpecialArgs;
        modules = [
          shared
          module
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # Move pre-existing dotfiles aside instead of hard-failing the rebuild.
            home-manager.backupFileExtension = "hm-bak";
            # Give home modules access to the fresh flake input (modules/fresh.nix
            # reads `fresh` from here to get its package).
            home-manager.extraSpecialArgs = { inherit fresh; };
            # Make plasma-manager's options available to every host's home.nix;
            # only active where programs.plasma.enable is set (modules/plasma-desktop.nix).
            home-manager.sharedModules = [
              plasma-manager.homeModules.plasma-manager
              # Central font families (config.desktop.fonts.*), applied to every
              # user — the one place that names a typeface.
              ./modules/home/fonts.nix
              # Shell + history (bash tuning, Atuin on Ctrl-R, one-time import),
              # identical on every host.
              ./modules/home/shell.nix
            ];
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
          extraSpecialArgs = { inherit nur; };
        };
      };
    };
}
