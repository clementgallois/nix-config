# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{ pkgs, inputs, ... }:
{
  imports = [
    inputs.nixos-hardware.nixosModules.apple-t2
    inputs.nixos-hardware.nixosModules.common-cpu-intel
    #./t2-network-notification-fix.nix
    ./t2-touchbar.nix
    # Include the results of the hardware scan.
    ./hardware-configuration.nix

    ./substituter.nix

    ../common
    ../common/users/clement

    ../common/optional/virtualization.nix

    ../common/optional/desktop-environment
    # gAmInG
    ../common/optional/steam.nix
    # ../common/optional/prism.nix

    # wifi network conf
    ../common/optional/network
  ];

  # Enable flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # hardware.apple-t2.kernelChannel = "latest";
  hardware.firmware = [
    (pkgs.stdenvNoCC.mkDerivation {
      name = "brcm-firmware-t2";

      src = inputs.brcm-firmware;
      # Tell Nix to ignore dangling symlinks pointing to the missing cypress folder
      dontCheckForBrokenSymlinks = true;

      installPhase = ''
        mkdir -p $out/lib/firmware
        # copy firmwares 
        cp -r lib/firmware/* $out/lib/firmware/

        # Find and delete all broken symlinks so the zstd compression step does not crash
        find $out/lib/firmware -xtype l -delete
      '';
    })
  ];

  boot = {
    loader = {
      systemd-boot = {
        # Bootloader.
        enable = true;
      };
      efi = {
        #canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
    };
    plymouth = {
      enable = true;
      # Default "bgrt" theme shows the vendor logo + a clean graphical LUKS password box
      theme = "tribar";
      # Scale UI for HiDPI panels (e.g. MacBook Retina); omit or set to 1 on 1080p screens
      extraConfig = ''
        [Daemon]
        DeviceScale=2
      '';
    };
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];
    # Hide the OS choice for bootloaders.
    # It's still possible to open the bootloader list by pressing any key
    # It will just not appear on screen unless a key is pressed (like space ?)
    loader.timeout = 0;

    # Blacklist the broken hardware clock module.
    # The system will rely entirely on systemd-timesyncd's saved time and NTP.
    # https://github.com/t2linux/fedora/pull/55#issuecomment-5535313054
    blacklistedKernelModules = [ "rtc_cmos" ];
  };
  # Download ram (use zram to make a compressed swap in ram when needed)
  zramSwap = {
    enable = true;
    priority = 100;
    algorithm = "lz4";
    memoryPercent = 50;
  };

  networking.hostName = "macbook-t2"; # Define your hostname.

  fonts.packages = with pkgs; [
    maple-mono.NF-unhinted
    maple-mono.NormalNL-NF-unhinted
  ];

  my.mango.extraConfig = ''
    # --- Display ---
    monitor_rule=name:^eDP-1$,scale:1.333333
    # Other tested scaling values:
    # monitor_rule=name:^eDP-1$,scale:1.25
    # monitor_rule=name:^eDP-1$,scale:1.6
    # -- monitor scale
    xwayland_ignore_scale=1
    # Match Xft.dpi to your scale factor (1.333333 * 96 = 128)
    exec_once=echo "Xft.dpi: 128" | xrdb -merge
  '';
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.firewall.checkReversePath = false;
  # Enable networking
  # networking.networkmanager.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable touchpad support
  # in gnome.nix
  # services.xserver.libinput.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  hardware.enableRedistributableFirmware = true;
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    git
    wget
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
