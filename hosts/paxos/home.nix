{ config, pkgs, ... }:

{
  home = {
    username = "mpanic2";
    homeDirectory = "/home/mpanic2";
    stateVersion = "26.05";
  };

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

  programs.firefox.enable = true;
}
