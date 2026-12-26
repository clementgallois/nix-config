{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    # nixpkgs.url = "https://releases.nixos.org/nixos/unstable/nixos-27.05pre1143173.0e38b80e8995/nixexprs.tar.zst";
    home-manager = {
      url = "github:nix-community/home-manager";
      # url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # compilation of hardware conf
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # private repo containing firmwares needed for macbook t2
    brcm-firmware = {
      url = "github:clementgallois/brcm-firmware/main";
      flake = false;
    };
    # secrets for nix
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # latest version of duxshell (2.2) for performance improvement
    # dms = {
    #   url = "github:duxlabs-dev/dux-shell/stable";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # Firefox Addons, packaged with nix
    firefox-addons = {
      url = "git+https://gitlab.com/rycee/nur-expressions.git?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      #home-manager,
      brcm-firmware,
      ...
    }@inputs:
    let
      inherit (self) outputs;
    in
    {
      overlays = import ./overlays { inherit inputs outputs; };

      nixosConfigurations = {
        "desktop" = nixpkgs.lib.nixosSystem {
          modules = [ ./hosts/desktop ];
          specialArgs = {
            inherit inputs;
            outputs = self;
          };
        };
        "macbook-t2" = nixpkgs.lib.nixosSystem {
          modules = [ ./hosts/macbook-t2 ];
          specialArgs = {
            inherit inputs;
            outputs = self;
          };
        };
        macbook-iso = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            # 1. Standard NixOS module for creating a bootable minimal ISO
            # (Change to installation-cd-graphical-calamares-plasma6.nix for a GUI)
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-graphical-calamares-gnome.nix"

            # 2. Add your hardware specifics (e.g., T2 linux modules)
            inputs.nixos-hardware.nixosModules.apple-t2

            # 3. Inject private firmwares
            (
              { pkgs, ... }:
              {
                hardware.firmware = [
                  (pkgs.stdenvNoCC.mkDerivation {
                    name = "brcm-firmware";
                    src = brcm-firmware;
                    # Tell Nix to ignore dangling symlinks pointing to the missing cypress folder
                    dontCheckForBrokenSymlinks = true;
                    installPhase = ''
                      mkdir -p $out/lib/firmware
                      cp -r lib/firmware/brcm $out/lib/firmware/

                      # Find and delete all broken symlinks so the zstd compression step does not crash
                      find $out/lib/firmware -xtype l -delete
                    '';
                  })
                ];
              }
            )
          ];
        };
      };
    };
}
