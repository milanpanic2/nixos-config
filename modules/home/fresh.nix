{ config, pkgs, fresh, ... }:

# Fresh — a non-modal, lightweight terminal editor (Rust).
# Config file are stored in modules/home/fresh direcotry (see below).
# Fresh may also scatter generated scaffolding (tsconfig.json, types/)
# into the dir — see .gitignore.
{
  home.packages = [
    fresh.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.pyrefly # `pyrefly lsp` on PATH — sole Python language server (types,
    # completion, navigation, diagnostics). Same binary VSCodium points at via
    # pyrefly.lspPath. Replaced basedpyright entirely. Ruff (format/lint) is the
    # project's .venv/bin/ruff, configured in fresh/config.json.
  ];

  # Directory-level out-of-store symlink. 
  xdg.configFile."fresh".source =
    config.lib.file.mkOutOfStoreSymlink "/etc/nixos/modules/home/fresh";
}
