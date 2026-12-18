# Archive handling for a KDE Plasma host. The GUI side is already covered: Ark
# (KDE's archive manager, with its Dolphin right-click "Extract/Compress" service
# menu) ships by default with the plasma6 module.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    zip
    unzip
    p7zip # .7z and broader format support (also used by Ark as a backend)
  ];
}
