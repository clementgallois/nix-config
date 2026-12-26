{ lib, ... }:
{
  imports = [
    ./gnome/specialisation.nix
    ./mango
    ./display-manager
  ];

  # Shared desktop plumbing (kept active once GNOME moves to a specialisation)
  # [KEEP]
  # Core privilege escalation daemon (required by udisks2, NetworkManager, gnome-disks, etc.)
  security.polkit.enable = lib.mkDefault true;
  # Secret Service provider (actively used by Noctalia, Element/Chromium, and Proton tokens)
  services.gnome.gnome-keyring.enable = lib.mkDefault true;
  # Non-root mounting and ejecting of USB drives/disks (works with any file manager and gnome-disks)
  services.udisks2.enable = lib.mkDefault true;

  # [OPTIONAL/ CAN BE REMOVED LATER]
  # Settings database for GTK/GNOME apps (Nautilus, Papers, etc.); removable if drop all dconf-based apps
  programs.dconf.enable = lib.mkDefault true;
  # Virtual filesystem for GTK file managers (Trash, SMB/SFTP mounts, MTP phones); removable if you move off GTK file managers
  services.gvfs.enable = lib.mkDefault true;

  # Maybe
  # services.hardware.bolt.enable = true; # thunderbolt 3 ?
}
