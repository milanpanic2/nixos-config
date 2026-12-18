{ config, lib, pkgs, ... }:

# Shared interactive-shell config, applied to EVERY user on every host via
# home-manager.sharedModules (see flake.nix). Host-agnostic on purpose — history
# behaviour should be identical everywhere. Two parts:
#   - bash: the stock defaults (HISTSIZE=500, overwrite-on-exit) silently drop
#     commands; set a huge append-only history as the baseline/fallback.
#   - atuin: owns Ctrl-R with a SQLite store (effectively unlimited, with exit
#     code / cwd / duration), shared across every shell including nix-shell,
#     which sources this same bashrc. Up-arrow stays plain bash.
{
  programs.bash = {
    enable = true;
    historySize = 1000000;
    historyFileSize = 2000000;
    historyControl = [ "ignoredups" "ignorespace" ];
    shellOptions = [ "histappend" ];
  };

  programs.atuin = {
    enable = true;
    flags = [ "--disable-up-arrow" ]; # keep Up = previous command, not Atuin search
    settings = {
      search_mode = "fuzzy";
      style = "compact";
      filter_mode = "global"; # Ctrl-R searches ALL history
    };
  };

  # Seed Atuin from an existing ~/.bash_history the FIRST time only.
  home.activation.atuinImportBashHistory =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      sentinel="$HOME/.local/share/atuin/.hm-bash-imported"
      if [ ! -e "$sentinel" ] && [ -f "$HOME/.bash_history" ]; then
        run ${config.programs.atuin.package}/bin/atuin import auto || true
        run mkdir -p "$(dirname "$sentinel")"
        run touch "$sentinel"
      fi
    '';
}
