{ pkgs, ... }:
{
  # Enable Podman virtualization
  virtualisation.podman = {
    enable = true;

    # Create a `docker` alias for podman
    dockerCompat = true;

    # Required for containers under podman-compose to be able to talk to each other
    defaultNetwork.settings.dns_enabled = true;

    # Periodically remove unused images and containers to save disk space
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # Useful packages for container management
  environment.systemPackages = with pkgs; [
    podman-compose
    podman-tui

    #vm
    qemu
  ];

  ## Virtual machine
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
  #virtualisation.spiceUSBRedirection.enable = true;
  services.udev.extraRules = ''
    # whitelist usb that can be redirected to vms (better than allowing everything in spiceUSBRedirection)
    # Alfa ACH 0bda:8812
    SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="8812", GROUP="kvm", MODE="0660"
  '';
}
