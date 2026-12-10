# THE one place to pick the fonts AND their sizes for everything — fontconfig,
# Plasma, Konsole, VSCodium, Neovim's terminal, etc. Change a family or a size
# here and it changes everywhere; nothing else names a typeface or a point size
# directly.
#
# Applied to every user automatically via home-manager.sharedModules in
# flake.nix, so no host has to remember to import it. Consumers read
# config.desktop.fonts.{sans,mono} and config.desktop.fonts.sizes.*.
#
# On point sizes and HiDPI: sizes are per-ROLE (UI chrome vs small labels vs
# terminal vs editor) rather than one global number, because those contexts
# genuinely want different sizes. But every role lives HERE, not scattered
# across the consumers. Pick sizes that land on integer device pixels at your
# host's desktop.scale: at scale 1.75 the compositor multiplies logical pt by
# 1.75, so only multiples of 4 hit whole pixels (8 → 14px, 12 → 21px, 16 → 28px);
# 11 → 19.25px and 13 → 22.75px fall on half-pixels and render soft under
# hinting.style "slight" (modules/desktop.nix). Scale is per-host (desktop.scale
# in each home.nix), so if a host runs a different scale, override the sizes it
# needs right here via config.desktop.fonts.sizes.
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
