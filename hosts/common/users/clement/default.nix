{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  ifTheyExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in
{
  users.mutableUsers = false;
  users.users.clement = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = ifTheyExist [
      "audio"
      "git"
      "libvirtd"
      "kvm"
      "networkmanager"
      "podman"
      "wheel"
      "scanner"
      "lp"
      "video"
      "dialout"
    ];

    #openssh.authorizedKeys.keys = lib.splitString "\n" (builtins.readFile ../../../../home/gabriel/ssh.pub);
    hashedPasswordFile = config.sops.secrets.clement_password.path;
    #packages = [pkgs.home-manager];
  };

  sops.secrets = {
    homelab_local_domain = {
      sopsFile = ./secrets.yaml;
      mode = "0400";
      owner = "clement";
    };
    litellm_api_key = {
      sopsFile = ./secrets.yaml;
      mode = "0400";
      owner = "clement";
    };
    clement_password = {
      sopsFile = ./secrets.yaml;
      neededForUsers = true;
    };
  };

  virtualisation.vmVariant = {
    users.users.clement.hashedPasswordFile = lib.mkForce null;
    users.users.clement.password = "nixos";
    sops.secrets.clement_password.neededForUsers = lib.mkForce false;
  };

  home-manager.backupFileExtension = "backup";
  # home-manager.users.clement = import "${inputs.self}/home/clement/${config.networking.hostName}.nix";
  home-manager.users.clement = import "${inputs.self}/home/clement/desktop.nix";

  #security.pam.services = {
  #swaylock = {};
  #hyprlock = {};
  #};
}
