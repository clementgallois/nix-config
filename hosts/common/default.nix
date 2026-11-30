# This file (and the global directory) holds config that i use on all hosts
{
  inputs,
  outputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ./vm_tweaks.nix
    ./openssh.nix
    ./sops.nix
    ./zsh.nix
    ./locale.nix
    ./audio-pipewire.nix
    ./gnome.nix
    ./keymap.nix
    ./kdeconnect.nix
    ./steam.nix
    ./scanner.nix
  ];

  # certifacte issue see https://emudhra.we-have-a-problem.com/ and https://github.com/NixOS/nixpkgs/pull/576401
  security.pki.caCertificateBlacklist = [
    # CVE-2026-111943
    "Comodo AAA Services root"
    # https://hg-edge.mozilla.org/projects/nss/rev/26d38a0c3fb81e7fb2acedbaf4c42dd21dce0517
    "emSign ECC Root CA - G3"
    # https://hg-edge.mozilla.org/projects/nss/rev/8159223c48ceeb1273a1915bca95a517294ab0e0
    "emSign Root CA - C1"
    "emSign ECC Root CA - C3"
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {
      inherit inputs outputs;
    };
  };

  fonts = {
    fontDir.enable = true;
    packages = with pkgs; [
      nerd-fonts.fira-code

      noto-fonts-color-emoji
    ];
  };

  nixpkgs = {
    #overlays = builtins.attrValues outputs.overlays;
    config = {
      allowUnfree = true;
    };
  };

  #hardware.enableRedistributableFirmware = true;
  #networking.domain = "m7.rs";

  # Increase open file limit for sudoers
  #security.pam.loginLimits = [
  #{
  #domain = "@wheel";
  #item = "nofile";
  #type = "soft";
  #value = "524288";
  #}
  #{
  #domain = "@wheel";
  #item = "nofile";
  #type = "hard";
  #value = "1048576";
  #}
  #];

  # Cleanup stuff included by default
  #services.speechd.enable = false;
}
