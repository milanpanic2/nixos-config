{ config, pkgs, ... }:

# KDE Plasma 6 desktop (Wayland). Pairs with graphical.nix.
{
  services.desktopManager.plasma6.enable = true;

  # Run the SDDM greeter and the session on Wayland.
  services.displayManager.sddm.wayland.enable = true;
  services.displayManager.defaultSession = "plasma";
}
