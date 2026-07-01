NixOS homelab: RTX 3090, X11+Openbox, Sunshine NVFBC streaming, K3s cluster.

## Usage

```bash
# Apply config changes live
sudo nixos-rebuild switch --flake /etc/nixos#nixos

# Apply config changes after reboot
sudo nixos-rebuild boot --flake /etc/nixos#nixos && sudo reboot
```

## Updating

All packages (sunshine, cuda, kernel modules, etc.) come from `nixpkgs`. Updating `nixpkgs` updates everything.

```bash
# Update all flake inputs (nixpkgs, home-manager)
nix flake update --flake /etc/nixos

# Update only nixpkgs (all packages: sunshine, cuda, etc.)
nix flake lock --update-input nixpkgs /etc/nixos

# Update only home-manager
nix flake lock --update-input home-manager /etc/nixos
```

After updating, rebuild to apply. Large nixpkgs jumps (months apart) may include breaking changes (e.g. dbus-daemon → dbus-broker) which block `switch` — use `boot` + reboot instead.
