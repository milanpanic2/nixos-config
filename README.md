NixOS homelab flake with two hosts:

- **nixos** — workstation/homelab (Ryzen 7950X, RTX 3090, RX 9070). XFCE + Chicago95, Sunshine NVFBC streaming, K3s cluster, Tailscale subnet router.
- **paxos** — hometown Moonlight client (AMD GPU). KDE Plasma, Tailscale client.

Each host lives under `hosts/<host>/` and composes shared modules from `modules/`.

## Usage

Pick the host with the `#<name>` flake attribute (`#nixos` or `#paxos`):

```bash
# Apply config changes live
sudo nixos-rebuild switch --flake /etc/nixos#nixos
sudo nixos-rebuild switch --flake /etc/nixos#paxos

# Apply config changes after reboot
sudo nixos-rebuild boot --flake /etc/nixos#nixos && sudo reboot
```

### First run

On a fresh system, flakes aren't enabled yet, so the *first* rebuild has to opt in on
the command line (the config enables them permanently after that):

```bash
sudo nixos-rebuild switch --flake /etc/nixos#nixos \
  --extra-experimental-features "nix-command flakes"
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
