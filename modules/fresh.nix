{ config, pkgs, fresh, ... }:

# Fresh — a non-modal, lightweight terminal editor (Rust), the live-edit
# counterpart to the fully-declarative nixvim. basedpyright drives Python LSP
# (the same engine as nixvim and code-server). There is no `programs.fresh`
# home-manager module, so we install the package from the `fresh` flake input
# (wired through home-manager.extraSpecialArgs in flake.nix) and manage config
# ourselves.
#
# KEY DIFFERENCE from nixvim: nixvim bakes the whole editor read-only into the
# /nix/store. Fresh's config and themes are instead mkOutOfStoreSymlink'd to real
# files under modules/fresh/ in THIS repo — so Fresh's Settings UI and Theme
# Editor can write to them LIVE, and the changes are git-tracked here. Workflow:
# tweak in the app, then `git add modules/fresh/` when you like it.
#
# IMPORTANT: we symlink the whole DIRECTORY (~/.config/fresh -> modules/fresh),
# NOT individual files. Fresh saves config atomically (write temp + rename over
# the target), and a rename over a per-file symlink DESTROYS the symlink and
# leaves a plain file behind — so Fresh would silently stop reading this repo.
# Symlinking the directory sidesteps that: the atomic rename happens *inside* the
# real repo dir, so Fresh's writes land here and persist. Fresh may also scatter
# generated scaffolding (tsconfig.json, types/) into the dir — see .gitignore.
{
  home.packages = [
    fresh.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.basedpyright # puts basedpyright-langserver on PATH, so `fresh` just works
  ];

  # Directory-level out-of-store symlink. String path (not a Nix path literal)
  # so the flake doesn't copy it into the immutable store — that's what keeps it
  # live-writable by Fresh.
  xdg.configFile."fresh".source =
    config.lib.file.mkOutOfStoreSymlink "/etc/nixos/modules/fresh";
}
