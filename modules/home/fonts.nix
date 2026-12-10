# THE one place to pick the fonts AND their sizes for everything
# 
# Applied to every user automatically via home-manager.sharedModules in
# flake.nix, so no host has to remember to import it. Consumers read
# config.desktop.fonts.{sans,mono} and config.desktop.fonts.sizes.*.
{ config, lib, ... }:

let
  cfg = config.desktop.fonts;
in
{
  options.desktop.fonts = {
    sans = lib.mkOption {
      type = lib.types.str;
      default = "Noto Sans";
      description = "Sans-serif family used across the desktop and apps.";
    };
    mono = lib.mkOption {
      type = lib.types.str;
      default = "Noto Sans Mono";
      description = "Monospace family for the terminal, editors, and code.";
    };

    sizes = {
      ui = lib.mkOption {
        type = lib.types.ints.positive;
        default = 12;
        description = "UI chrome: general text, menus, toolbars, window titles, fixed-width widgets.";
      };
      small = lib.mkOption {
        type = lib.types.ints.positive;
        default = 8;
        description = "Small secondary labels (Plasma's `small` font role).";
      };
      terminal = lib.mkOption {
        type = lib.types.ints.positive;
        default = 12;
        description = "Terminal emulator (Konsole profile).";
      };
      editor = lib.mkOption {
        type = lib.types.ints.positive;
        default = 16;
        description = "Code editor (VSCodium) and its integrated terminal.";
      };
    };
  };

  # System-wide fontconfig default, derived from the families above. Every host
  # inherits this — the per-host fontconfig blocks are gone.
  config.fonts.fontconfig.defaultFonts = {
    sansSerif = [ cfg.sans ];
    monospace = [ cfg.mono ];
  };
}
