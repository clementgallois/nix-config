{ lib, ... }:
{
  specialisation.gnome.configuration = {
    imports = [
      ./default.nix
      ../display-manager/gdm.nix
    ];

    system.nixos.tags = [ "gnome" ];

    # Override the main profile's display manager inside the GNOME specialisation
    services.displayManager.regreet.enable = lib.mkForce false;
    services.greetd.enable = lib.mkForce false;
  };
}
