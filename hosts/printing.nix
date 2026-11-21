# Printing and scanning, shared by every NixOS host: CUPS with a spread of
# vendor drivers, Avahi for finding network printers, and SANE for scanners.
{ pkgs, ... }:

{
  services.printing = {
    enable = true;
    # Driverless IPP printers need none of these; they cover the rest.
    drivers = with pkgs; [
      gutenprint # many Canon/Epson/HP/Lexmark models
      hplip # HP
      brlaser # Brother laser
      epson-escpr2 # Epson inkjet
    ];
  };

  # mDNS discovery of network/AirPrint printers.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # GUI for adding and managing printers.
  programs.system-config-printer.enable = true;

  # Scanners (all-in-ones); hplip adds the HP backend.
  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.hplipWithPlugin ];
  };
}
