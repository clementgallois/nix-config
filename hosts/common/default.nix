# This file (and the global directory) holds config that i use on all hosts
{
  inputs,
  outputs,
  pkgs,
  config,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ./openssh.nix
    ./sops.nix
    ./zsh.nix
    ./locale.nix
    ./audio-pipewire.nix
    ./keymap.nix
    ./kdeconnect.nix
    ./scanner.nix
  ];

  # certifacte issue see https://emudhra.we-have-a-problem.com/ and https://github.com/NixOS/nixpkgs/pull/576401
  security.pki.caCertificateBlacklist = [
    # CVE-2026-111943
    "Comodo AAA Services root"
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = {
      inherit inputs outputs;
    };
  };

  fonts = {
    packages = with pkgs; [
      # nerd-fonts.fira-code
      inter
      noto-fonts
      noto-fonts-color-emoji
      maple-mono.NF-unhinted
      maple-mono.NormalNL-NF-unhinted
    ];
    fontconfig.defaultFonts = {
      sansSerif = [
        "Inter"
        "Noto Sans"
      ];
      serif = [ "Noto Serif" ];
      monospace = [ "Maple Mono Normal NL NF" ]; # cant define ligature override
      emoji = [ "Noto Color Emoji" ];
    };
  };

  nixpkgs = {
    overlays = builtins.attrValues outputs.overlays;
    config = {
      allowUnfree = true;
    };
  };

  sops.secrets."nix_github_access_token" = {
    # for convenience but should be moved as secret are not specific to the user anymore
    sopsFile = ./users/clement/secrets.yaml;
  };

  sops.templates."nix-access-tokens.conf" = {
    content = ''
      access-tokens = github.com=${config.sops.placeholder."nix_github_access_token"}
    '';
    # Readable by both nix-daemon (root) and wheel users (nh, nix flake update)
    mode = "0440";
    group = "wheel";
  };

  # Leading '!' avoids failing before sops renders the template on first boot
  nix.extraOptions = ''
    !include ${config.sops.templates."nix-access-tokens.conf".path}
  '';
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
