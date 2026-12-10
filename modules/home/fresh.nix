{ config, pkgs, fresh, ... }:

# Fresh — a non-modal, lightweight terminal editor (Rust).
# Config file are stored in modules/home/fresh direcotry (see below).
# Fresh may also scatter generated scaffolding (tsconfig.json, types/)
# into the dir — see .gitignore.
{
  home.packages = [
    fresh.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.basedpyright # basedpyright-langserver on PATH needed for simplicity
  ];

  # Directory-level out-of-store symlink. 
  xdg.configFile."fresh".source =
    config.lib.file.mkOutOfStoreSymlink "/etc/nixos/modules/home/fresh";
}
