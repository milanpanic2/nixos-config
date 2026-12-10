# Archive handling for an XFCE host: CLI tools + a GTK archive manager + the
# Thunar right-click "Extract Here" / "Create Archive" integration.
#
# NixOS module (not home-manager): the right-click entries are registered via
# programs.thunar.plugins, which is system-level. Import from a host's
# configuration.nix. Reusable across hosts — only pulls Thunar's plugin in, it
# does not force a desktop.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    zip
    unzip
    p7zip # optional: adds .7z (+ broader format) support; drop if you only need .zip
    xarchiver # GUI archive manager (GTK, fits XFCE/Chicago95)
  ];

  # Adds "Extract Here" / "Create Archive" to Thunar's context menu; it shells
  # out to the tools above (unzip/zip/7z) to do the actual work.
  programs.thunar.plugins = [ pkgs.thunar-archive-plugin ];
}
