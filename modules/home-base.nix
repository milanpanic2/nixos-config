{ config, pkgs, ... }:

# Shared home-manager baseline imported by every host's home.nix.
# Keeps git identity, fontconfig defaults, and home-manager itself in one place.
{
  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings.user = {
      name = "Milan Panic";
      email = "pax7748@gmail.com";
    };
  };

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Noto Sans" ];
    monospace = [ "Noto Sans Mono" ];
  };
}
