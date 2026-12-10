{
  description = "NixOS homelab (nixos: RTX 3090, Sunshine KMS on Plasma/Wayland, K3s) + hometown Moonlight client (paxos)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Kernel-only snapshot, pinned independently of the main nixpkgs so we can
    # take security patches for linux 6.18.x (CVE-2026-98432, fixed in 6.18.56)
    # without dragging the whole system onto a newer unstable. Only consumed by
    # boot.kernelPackages on the nixos host; bump the rev to get newer patches.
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

    # Neovim configured entirely in Nix (programs.nixvim). The whole editor is
    # one home-manager module (modules/nixvim.nix) baked into the store — no
    # ~/.config/nvim dotfiles, no plugin manager at runtime.
    #
    # Deliberately NOT following our nixpkgs: this repo pins an older nixpkgs
    # (26.11) while nixvim tracks a newer one (27.05). Forcing nixvim onto our
    # old packages mismatches its module code against its plugins — the classic
    # source of "neovim breakage". Letting it bring its own version-matched
    # nixpkgs (one extra eval) is nixvim's documented, reliable setup.
    nixvim.url = "github:nix-community/nixvim";

    # Fresh — a non-modal terminal editor (Rust). No home-manager module exists,
    # so modules/fresh.nix just consumes this package and writes config via
    # mkOutOfStoreSymlink. Brings its own nixpkgs (not followed) like nixvim.
    fresh.url = "github:sinelaw/fresh";
  };

  outputs = { self, nixpkgs, nixpkgs-kernel, home-manager, plasma-manager, nixvim, fresh, ... }:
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
        specialArgs = { inherit nixpkgs-kernel; };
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
              nixvim.homeModules.nixvim
              # Central font families (config.desktop.fonts.*), applied to every
              # user — the one place that names a typeface.
              ./modules/fonts.nix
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
        };
      };
    };
}
