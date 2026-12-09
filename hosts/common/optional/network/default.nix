{
  imports = [
    ./wifi_home_main.nix
  ];

  networking.networkmanager.enable = true;
  # services.avahi.enable = false;

}
