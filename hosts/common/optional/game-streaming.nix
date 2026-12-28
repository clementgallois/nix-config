{ config, ... }:
{
  programs.steam.enable = true;

  # Headless streaming user; render grants AMD GPU access outside seat0
  users.users.gaming = {
    isNormalUser = true;
    uid = 2001;
    extraGroups = [ "render" ];
  };

  networking.networkmanager.wifi.powersave = false;
  # Declare magic-packet WoL and WoWLAN defaults for NetworkManager
  # https://www.networkmanager.dev/docs/api/1.36/settings-802-3-ethernet.html
  # https://networkmanager.dev/docs/api/1.44/settings-802-11-wireless.html
  networking.networkmanager.settings.connection = {
    "ethernet.wake-on-lan" = 64;
    "wifi.wake-on-wlan" = 8;
  };

  # Allow the moonshine# services.udev.extraRules = ''
  #   KERNEL=="uhid", GROUP="moonshine", MODE="0660"
  # '';
  #
  services.moonshine = {
    enable = true;
    user = "gaming";
    firewallInterfaces = [
      "wlp7s0" # Active Wi-Fi interface
      "enp6s0" # Wired Ethernet (ready if plugged in later)
    ];
    environment.MOONSHINE_LOG = "moonshine=info,moonshine::tls=error";

    settings = {
      name = "NixOS-Desktop";
      application = [
        {
          title = "Steam";
          command = [
            "/run/current-system/sw/bin/steam"
            "-steamos3"
            "steam://open/bigpicture"
          ];
          steam_integration = true;
          stdout = "journal";
          stderr = "journal";
        }
      ];
    };
  };

  # Ensure lingering user manager and D-Bus session exist before Moonshine starts
  systemd.services."moonshine@gaming" = {
    requires = [ "user@${toString config.users.users.gaming.uid}.service" ];
    after = [ "user@${toString config.users.users.gaming.uid}.service" ];

    # Drop the `input` group forced by nixpkgs while preserving `moonshine` from the base unit
    # serviceConfig.SupplementaryGroups = lib.mkForce [ "uinput" ];
  };
}
