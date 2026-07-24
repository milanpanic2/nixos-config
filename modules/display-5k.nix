{ config, pkgs, ... }:

# 5K dummy-plug streaming display (NixOS/system layer). X11-specific and
# host-specific: it makes the NVIDIA driver accept a 5120x2880 mode the
# dummy-plug EDID doesn't advertise, so Moonlight can request it. Opt-in — a
# Plasma/Wayland host or a headless server never imports this. Pairs with the
# per-user HiDPI scaling (xfconf + home.pointerCursor) in hosts/nixos/home.nix.
{
  # Pin the X server at 96 DPI; HiDPI is done via XFCE integer 2x scaling
  # (hosts/nixos/home.nix). Stops the dummy-plug EDID's physical size
  # double-scaling fonts.
  services.xserver.dpi = 96;

  # Apps that draw their own client-side cursors (Electron/VSCodium, etc.) read
  # XCURSOR_SIZE rather than the X server cursor. Exported at the PAM/session
  # level because the DM-launched XFCE session doesn't source home-manager's
  # session vars. Keep in sync with Gtk/CursorThemeSize in hosts/nixos/home.nix.
  environment.sessionVariables.XCURSOR_SIZE = "43";

  # The dummy-plug EDID only advertises up to 4K, so X never creates a 5K mode and
  # Moonlight's 5120x2880 request black-screens. Define the mode ourselves and let
  # the NVIDIA driver accept it even though it's not in the EDID.
  services.xserver.monitorSection = ''
    Modeline "5120x2880" 469.00 5120 5168 5200 5280 2880 2883 2891 2960 +hsync -vsync
    Option "DPMS" "false"
  '';
  services.xserver.deviceSection = ''
    Option "ModeValidation" "AllowNonEdidModes,NoMaxPClkCheck,NoEdidMaxPClkCheck,NoVirtualSizeCheck"
  '';
  services.xserver.screenSection = ''
    SubSection "Display"
      Depth 24
      Modes "5120x2880" "3840x2160"
      Virtual 5120 2880
    EndSubSection
  '';
}
