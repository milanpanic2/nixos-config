{ config, pkgs, ... }:

# Chicago95 (Windows 95) *look* — home-manager module, imported from a host's
# home.nix. Pure theme: no HiDPI/scaling here (the host owns that), so removing
# this import drops back to the default XFCE theme while HiDPI stays intact.
let
  # xfwm4 ignores WindowScalingFactor and blits its titlebar/button pixmaps at 1x.
  # Chicago95 ships 2x pixmaps in xfwm4_hidpi/, but xfwm4 only reads the xfwm4/
  # folder — so repackage the theme with the hidpi pixmaps as the active folder.
  chicago95-hidpi = pkgs.runCommand "chicago95-hidpi" { } ''
    mkdir -p $out/share/themes/Chicago95-HiDPI
    cp -r ${pkgs.chicago95}/share/themes/Chicago95/. $out/share/themes/Chicago95-HiDPI/
    chmod -R u+w $out/share/themes/Chicago95-HiDPI
    rm -rf $out/share/themes/Chicago95-HiDPI/xfwm4
    cp -r ${pkgs.chicago95}/share/themes/Chicago95/xfwm4_hidpi \
          $out/share/themes/Chicago95-HiDPI/xfwm4
  '';
in
{
  # Chicago95 theme for GTK apps (Thunar, Firefox chrome, etc.)
  gtk = {
    enable = true;
    font = {
      name = "Noto Sans";
      size = 11;
    };
    theme = {
      name = "Chicago95";
      package = pkgs.chicago95;
    };
    iconTheme = {
      name = "Chicago95";
      package = pkgs.chicago95;
    };
  };

  xfconf.settings = {
    xsettings = {
      "Net/ThemeName" = "Chicago95";
      "Net/IconThemeName" = "Chicago95";
      "Gtk/FontName" = "Noto Sans 11";
    };
    # Window borders/titlebars (HiDPI pixmap variant).
    xfwm4 = {
      "general/theme" = "Chicago95-HiDPI";
      "general/title_font" = "Noto Sans Bold 9";
    };
  };

  home.packages = [ chicago95-hidpi ];
}
