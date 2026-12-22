{ pkgs, ... }:
{
  # Temporary desktop app list to trim or swap freely without system rebuilds
  home.packages = with pkgs; [
    nautilus
    loupe
    papers
    decibels
    showtime
    simple-scan
    baobab
    gnome-clocks
    gnome-calculator
    gnome-weather
    gnome-calendar
    gnome-text-editor
    gnome-maps
    gnome-system-monitor
    snapshot # preview webcam before meeting ?
    seahorse # gui for gnome-keyring
    gnome-disk-utility # gui for disk/formating/iso
  ];
}
